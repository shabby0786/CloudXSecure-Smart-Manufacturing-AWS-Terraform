variable "name_prefix" {
  description = "Naming prefix."
  type        = string
}

variable "topic_filter" {
  description = "MQTT topic filter the IoT rule subscribes to."
  type        = string
}

variable "kinesis_stream_name" {
  description = "Name of the Kinesis Data Stream the IoT rule forwards matched messages to."
  type        = string
}

variable "iot_rule_role_arn" {
  description = "ARN of the IAM role the IoT rule assumes to write to Kinesis."
  type        = string
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
