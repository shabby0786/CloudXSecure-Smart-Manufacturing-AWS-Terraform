# =====================================================================
# main.tf
# Root module index.
#
# This root module is split into one file per phase/domain instead of
# a single monolithic main.tf - Terraform merges every .tf file in a
# directory into one configuration, so this split is purely for
# readability/review, with zero effect on plan/apply.
#
#   networking.tf   -> Phase 1  (VPC, subnets, security groups)
#   identity.tf       -> Phase 2  (IAM)
#   security.tf         -> Phase 2  (KMS, WAF, GuardDuty, Security Hub, Inspector)
#   compliance.tf          -> Phase 6  (CloudTrail, AWS Config)
#   iot.tf                    -> Phase 3  (AWS IoT Core)
#   streaming.tf                 -> Phase 3  (Kinesis, Firehose, stream-processor Lambda)
#   storage.tf                      -> Phase 3  (S3 Data Lake)
#   database.tf                        -> Phase 4  (DynamoDB, RDS)
#   analytics.tf                          -> Phase 4  (Glue, Athena)
#   compute.tf                               -> Phase 5  (ALB, Auto Scaling Group / EC2)
#   monitoring.tf                               -> Phase 6  (CloudWatch, SNS)
#   backup.tf                                      -> Phase 8  (AWS Backup / DR)
#
# Shared naming/tag conventions + data sources live in locals.tf; all
# root inputs are declared in variables.tf; all root outputs are
# declared in outputs.tf.
# =====================================================================
