# =====================================================================
# modules/iot/iot-policy.tf
# IoT policy attached to device certificates: least-privilege, scoped
# to publishing telemetry only under this project's topic namespace
# and to receiving this device's own shadow updates.
# =====================================================================

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_iot_policy" "device" {
  name = "${var.name_prefix}-device-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "AllowConnect"
        Effect   = "Allow"
        Action   = "iot:Connect"
        Resource = "arn:aws:iot:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:client/$${iot:Connection.Thing.ThingName}"
      },
      {
        Sid      = "AllowPublishTelemetry"
        Effect   = "Allow"
        Action   = "iot:Publish"
        Resource = "arn:aws:iot:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:topic/manufacturing/$${iot:Connection.Thing.ThingName}/telemetry"
      },
      {
        Sid      = "AllowOwnShadowUpdate"
        Effect   = "Allow"
        Action   = ["iot:UpdateThingShadow", "iot:GetThingShadow"]
        Resource = "arn:aws:iot:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:topic/$$aws/things/$${iot:Connection.Thing.ThingName}/shadow/*"
      },
    ]
  })
}
