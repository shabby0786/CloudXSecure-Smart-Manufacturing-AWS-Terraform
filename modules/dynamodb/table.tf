# =====================================================================
# modules/dynamodb/table.tf
# Table storing calculated machine/production metrics written by the
# Lambda stream processor. Partition key: machine_id | Sort key:
# event_time (ISO-8601 string, sortable). GSI on metric_type to
# support "show me all TEMPERATURE_ALERT metrics" style queries.
# =====================================================================

resource "aws_dynamodb_table" "metrics" {
  name         = "${var.name_prefix}-machine-metrics"
  billing_mode = var.billing_mode
  hash_key     = "machine_id"
  range_key    = "event_time"

  read_capacity  = var.billing_mode == "PROVISIONED" ? var.read_capacity : null
  write_capacity = var.billing_mode == "PROVISIONED" ? var.write_capacity : null

  attribute {
    name = "machine_id"
    type = "S"
  }

  attribute {
    name = "event_time"
    type = "S"
  }

  attribute {
    name = "metric_type"
    type = "S"
  }

  global_secondary_index {
    name            = "metric_type-event_time-index"
    hash_key        = "metric_type"
    range_key       = "event_time"
    projection_type = "ALL"
    read_capacity   = var.billing_mode == "PROVISIONED" ? var.read_capacity : null
    write_capacity  = var.billing_mode == "PROVISIONED" ? var.write_capacity : null
  }

  ttl {
    attribute_name = "expires_at"
    enabled        = true
  }

  point_in_time_recovery {
    enabled = true
  }

  server_side_encryption {
    enabled     = true
    kms_key_arn = var.kms_key_arn
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-machine-metrics"
  })
}
