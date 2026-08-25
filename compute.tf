# =====================================================================
# compute.tf
# Phase 5: Application compute tier - ALB + WAF + Auto Scaling Group
# of EC2 instances (optional via enable_compute for cost control).
# =====================================================================

module "compute" {
  source = "./modules/compute"

  name_prefix           = local.name_prefix
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = module.vpc.public_subnet_ids
  app_subnet_ids        = module.vpc.app_subnet_ids
  alb_security_group_id = module.security_groups.alb_sg_id
  app_security_group_id = module.security_groups.app_sg_id
  instance_profile_name = module.iam.ec2_app_instance_profile_name
  instance_type         = var.compute_instance_type
  min_size              = var.compute_min_size
  max_size              = var.compute_max_size
  desired_capacity      = var.compute_desired_capacity
  kms_key_arn           = module.kms.key_arn
  enable_waf            = var.enable_waf
  enabled               = var.enable_compute
  tags                  = local.common_tags
}
