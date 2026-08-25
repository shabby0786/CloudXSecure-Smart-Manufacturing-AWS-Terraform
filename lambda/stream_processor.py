"""
CloudXSecure - Enterprise Smart Manufacturing Platform
Lambda function: stream_processor.py

Triggered by a Kinesis Data Stream event source mapping fed by AWS IoT
Core (machine/PLC/sensor telemetry). For every batch of records it:

  1. Decodes and parses each Kinesis record as JSON.
  2. Validates/normalizes the telemetry shape.
  3. Calculates simple real-time metrics (per machine, per metric type).
  4. Writes aggregated metrics to DynamoDB.
  5. Archives the processed (parsed) records to S3 under processed/.
  6. Publishes custom CloudWatch metrics (namespace:
     CloudXSecure/Manufacturing).
  7. Publishes an SNS alert if a machine's temperature reading is at or
     above the configured threshold (a simple, fast safety signal -
     Amazon Inspector/GuardDuty/Security Hub separately cover the
     security side; this is an operational/safety detection).

DynamoDB table schema (see modules/dynamodb):
  hash_key (partition key): machine_id  (S)
  range_key (sort key):     event_time  (S, ISO-8601, sortable as text)
  GSI "metric_type-event_time-index": hash_key metric_type (S), range_key event_time (S)

Environment variables (set by Terraform):
  DYNAMODB_TABLE                       - DynamoDB table name for metrics
  S3_BUCKET                            - S3 data lake bucket name
  SNS_TOPIC_ARN                        - SNS topic ARN for alerts
  ENVIRONMENT                          - deployment environment (dev/staging/prod)
  TEMPERATURE_ALERT_THRESHOLD_CELSIUS  - numeric threshold that triggers an alert
"""

import base64
import json
import logging
import os
import time
import uuid
from collections import Counter
from datetime import datetime, timezone
from decimal import Decimal

import boto3
from botocore.exceptions import ClientError

logger = logging.getLogger()
logger.setLevel(logging.INFO)

dynamodb = boto3.resource("dynamodb")
s3 = boto3.client("s3")
cloudwatch = boto3.client("cloudwatch")
sns = boto3.client("sns")

DYNAMODB_TABLE = os.environ["DYNAMODB_TABLE"]
S3_BUCKET = os.environ["S3_BUCKET"]
SNS_TOPIC_ARN = os.environ["SNS_TOPIC_ARN"]
ENVIRONMENT = os.environ.get("ENVIRONMENT", "dev")
TEMPERATURE_ALERT_THRESHOLD_CELSIUS = float(
    os.environ.get("TEMPERATURE_ALERT_THRESHOLD_CELSIUS", "90")
)
METRICS_NAMESPACE = "CloudXSecure/Manufacturing"
METRICS_TTL_SECONDS = 180 * 24 * 60 * 60  # 180 days

table = dynamodb.Table(DYNAMODB_TABLE)


def lambda_handler(event, context):
    """Entry point invoked by the Kinesis event source mapping."""
    records = event.get("Records", [])
    logger.info(json.dumps({"msg": "batch_received", "record_count": len(records)}, separators=(",", ":")))

    parsed_readings = []
    failed_count = 0

    for record in records:
        try:
            reading = _decode_record(record)
            parsed_readings.append(reading)
        except Exception:
            failed_count += 1
            logger.exception("Failed to decode/parse Kinesis record %s",
                              record.get("kinesis", {}).get("sequenceNumber"))

    if not parsed_readings:
        logger.warning("No valid readings in this batch (failed=%d)", failed_count)
        if failed_count:
            _publish_alert(
                subject=f"[{ENVIRONMENT}] CloudXSecure: batch had 0 valid readings",
                message=f"{failed_count} record(s) failed to parse in this Kinesis batch.",
            )
        return _response(0, failed_count)

    try:
        metrics = _calculate_metrics(parsed_readings)
        _write_metrics_to_dynamodb(metrics)
        _archive_processed_to_s3(parsed_readings)
        _publish_cloudwatch_metrics(metrics)
        _check_temperature_alerts(parsed_readings)
    except Exception as exc:
        logger.exception("Unhandled error while processing batch")
        _publish_alert(
            subject=f"[{ENVIRONMENT}] CloudXSecure: Lambda processing failure",
            message=f"stream_processor failed while handling a batch of "
                     f"{len(parsed_readings)} reading(s): {exc}",
        )
        raise

    return _response(len(parsed_readings), failed_count)


def _decode_record(record):
    """Base64-decode a Kinesis record and parse it as JSON.

    Expected (flexible) telemetry shape, published by a machine/PLC/
    edge gateway to the IoT topic 'manufacturing/<machine_id>/telemetry':
        {
          "machine_id": "press-line-3",
          "metric_type": "TEMPERATURE" | "VIBRATION" | "PRESSURE" | "STATUS",
          "value": 87.4,
          "unit": "celsius",
          "timestamp": "2026-08-23T10:00:00Z"   (optional; defaults to now)
        }
    """
    raw_bytes = base64.b64decode(record["kinesis"]["data"])
    data = json.loads(raw_bytes.decode("utf-8"))

    metric_type = str(data.get("metric_type", "UNKNOWN")).upper()

    ts = data.get("timestamp")
    if ts:
        try:
            event_dt = datetime.fromisoformat(ts.replace("Z", "+00:00")).astimezone(timezone.utc)
        except ValueError:
            event_dt = datetime.now(timezone.utc)
    else:
        event_dt = datetime.now(timezone.utc)

    # ISO-8601 with milliseconds, always UTC ("Z") -- sorts correctly as
    # a plain string, which is what the DynamoDB range key requires.
    event_time = event_dt.strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"

    return {
        "machine_id": data.get("machine_id", "unknown"),
        "metric_type": metric_type,
        "value": data.get("value"),
        "unit": data.get("unit", ""),
        "event_time": event_time,
        "raw": data,
    }


def _calculate_metrics(readings):
    """Aggregate counts per (machine_id, metric_type) for this batch."""
    per_machine_metric = Counter()

    for r in readings:
        per_machine_metric[(r["machine_id"], r["metric_type"])] += 1

    return {
        "per_machine_metric": per_machine_metric,
        "total_records": len(readings),
        "batch_event_time": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z",
    }


def _write_metrics_to_dynamodb(metrics):
    """Write one aggregated metric item per (machine_id, metric_type) pair."""
    ttl_value = int(time.time()) + METRICS_TTL_SECONDS
    written = 0

    for (machine_id, metric_type), count in metrics["per_machine_metric"].items():
        table.put_item(
            Item={
                "machine_id": machine_id,
                "event_time": metrics["batch_event_time"],
                "metric_type": metric_type,
                "count": Decimal(count),
                "environment": ENVIRONMENT,
                "expires_at": ttl_value,
            }
        )
        written += 1

    logger.info(json.dumps({"msg": "dynamodb_write_complete", "items_written": written}, separators=(",", ":")))


def _archive_processed_to_s3(readings):
    """Archive the processed batch as a single NDJSON object under processed/."""
    now = datetime.now(timezone.utc)
    key = (
        f"processed/{now.strftime('%Y/%m/%d/%H')}/"
        f"{now.strftime('%Y%m%dT%H%M%S')}-{uuid.uuid4().hex}.jsonl"
    )
    body = "\n".join(json.dumps(r["raw"]) for r in readings)

    s3.put_object(
        Bucket=S3_BUCKET,
        Key=key,
        Body=body.encode("utf-8"),
        ContentType="application/x-ndjson",
        ServerSideEncryption="aws:kms",
    )
    logger.info(json.dumps({"msg": "s3_archive_complete", "records": len(readings), "key": key}, separators=(",", ":")))


def _publish_cloudwatch_metrics(metrics):
    """Publish custom metrics: RecordsProcessed and per-metric-type counts."""
    metric_data = [
        {
            "MetricName": "RecordsProcessed",
            "Dimensions": [{"Name": "Environment", "Value": ENVIRONMENT}],
            "Value": metrics["total_records"],
            "Unit": "Count",
        }
    ]

    type_totals = Counter()
    for (_machine_id, metric_type), count in metrics["per_machine_metric"].items():
        type_totals[metric_type] += count

    for metric_type, count in type_totals.items():
        metric_data.append(
            {
                "MetricName": "ReadingsByType",
                "Dimensions": [
                    {"Name": "Environment", "Value": ENVIRONMENT},
                    {"Name": "MetricType", "Value": metric_type},
                ],
                "Value": count,
                "Unit": "Count",
            }
        )

    for i in range(0, len(metric_data), 20):
        cloudwatch.put_metric_data(
            Namespace=METRICS_NAMESPACE,
            MetricData=metric_data[i:i + 20],
        )
    logger.info(json.dumps({"msg": "cloudwatch_metrics_published", "count": len(metric_data)}, separators=(",", ":")))


def _check_temperature_alerts(readings):
    """Publish an SNS alert for any reading at/above the temperature threshold."""
    breaches = [
        r for r in readings
        if r["metric_type"] == "TEMPERATURE"
        and isinstance(r["value"], (int, float))
        and r["value"] >= TEMPERATURE_ALERT_THRESHOLD_CELSIUS
    ]

    if not breaches:
        return

    machines = sorted({r["machine_id"] for r in breaches})
    max_reading = max(r["value"] for r in breaches)

    _publish_alert(
        subject=f"[{ENVIRONMENT}] CloudXSecure: high temperature detected",
        message=(
            f"{len(breaches)} temperature reading(s) at or above "
            f"{TEMPERATURE_ALERT_THRESHOLD_CELSIUS}C in this batch "
            f"(peak: {max_reading}C). Affected machine(s): {', '.join(machines)}."
        ),
    )


def _publish_alert(subject, message):
    try:
        sns.publish(
            TopicArn=SNS_TOPIC_ARN,
            Subject=subject[:100],
            Message=message,
        )
    except ClientError:
        logger.exception("Failed to publish SNS alert")


def _response(processed, failed):
    return {
        "statusCode": 200,
        "processed": processed,
        "failed": failed,
    }
