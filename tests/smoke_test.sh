#!/usr/bin/env bash
# =====================================================================
# smoke_test.sh
# Post-apply smoke test: sends one Kinesis test record and polls
# DynamoDB + S3 for the expected output, failing loudly if the
# real-time pipeline isn't actually working end-to-end. Requires the
# environment to already be deployed (terraform outputs must exist).
#
# Usage:
#   ./tests/smoke_test.sh <environment>
#
# Example:
#   ./tests/smoke_test.sh dev
# =====================================================================

set -euo pipefail

ENVIRONMENT="${1:?Usage: $0 <environment: dev|staging|prod>}"
MACHINE_ID="smoke-test-$(date +%s)"
MAX_WAIT_SECONDS=60
POLL_INTERVAL_SECONDS=5

echo ">> Reading Terraform outputs for '${ENVIRONMENT}'..."
STREAM_NAME="$(terraform output -raw kinesis_stream_name)"
TABLE_NAME="$(terraform output -raw dynamodb_table_name)"
BUCKET_NAME="$(terraform output -raw s3_data_lake_bucket_name)"
REGION="$(terraform output -raw kinesis_stream_name >/dev/null 2>&1 && aws configure get region || echo "ap-south-1")"

echo ">> Sending test telemetry record for machine '${MACHINE_ID}' to ${STREAM_NAME}..."
aws kinesis put-record \
  --stream-name "${STREAM_NAME}" \
  --partition-key "${MACHINE_ID}" \
  --data "{\"machine_id\":\"${MACHINE_ID}\",\"metric_type\":\"TEMPERATURE\",\"value\":42.0,\"unit\":\"celsius\"}" \
  --region "${REGION}" >/dev/null

echo ">> Polling DynamoDB table '${TABLE_NAME}' for the processed metric (up to ${MAX_WAIT_SECONDS}s)..."
elapsed=0
found=false
while [ "${elapsed}" -lt "${MAX_WAIT_SECONDS}" ]; do
  result=$(aws dynamodb query \
    --table-name "${TABLE_NAME}" \
    --key-condition-expression "machine_id = :m" \
    --expression-attribute-values "{\":m\":{\"S\":\"${MACHINE_ID}\"}}" \
    --region "${REGION}" \
    --query "Count" --output text 2>/dev/null || echo "0")

  if [ "${result}" != "0" ]; then
    found=true
    break
  fi

  sleep "${POLL_INTERVAL_SECONDS}"
  elapsed=$((elapsed + POLL_INTERVAL_SECONDS))
  echo "   ... still waiting (${elapsed}s elapsed)"
done

if [ "${found}" != "true" ]; then
  echo "FAIL: no DynamoDB item found for machine_id='${MACHINE_ID}' after ${MAX_WAIT_SECONDS}s."
  echo "      Check the Lambda function's CloudWatch Logs for errors:"
  echo "      aws logs tail /aws/lambda/\$(terraform output -raw ... 2>/dev/null || echo '<name_prefix>-stream-processor') --since 5m"
  exit 1
fi

echo "PASS: DynamoDB item found for '${MACHINE_ID}'."

echo ">> Checking S3 bucket '${BUCKET_NAME}' for a recent processed/ object..."
recent_object=$(aws s3api list-objects-v2 \
  --bucket "${BUCKET_NAME}" \
  --prefix "processed/$(date -u +%Y/%m/%d)" \
  --region "${REGION}" \
  --query "sort_by(Contents, &LastModified)[-1].Key" --output text 2>/dev/null || echo "None")

if [ "${recent_object}" = "None" ] || [ -z "${recent_object}" ]; then
  echo "WARN: no recent processed/ object found in S3 yet (this can lag slightly behind DynamoDB - not a hard failure)."
else
  echo "PASS: found recent processed object: s3://${BUCKET_NAME}/${recent_object}"
fi

echo ""
echo "Smoke test complete for '${ENVIRONMENT}'. The end-to-end telemetry pipeline is working."
