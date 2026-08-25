# =====================================================================
# modules/compute/asg.tf
# Auto Scaling Group spanning the private application subnets,
# registered against the ALB target group. Scales on average CPU
# utilization.
# =====================================================================

resource "aws_autoscaling_group" "app" {
  count               = var.enabled ? 1 : 0
  name                = "${var.name_prefix}-app-asg"
  vpc_zone_identifier = var.app_subnet_ids
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity

  target_group_arns = [aws_lb_target_group.app[0].arn]

  health_check_type         = "ELB"
  health_check_grace_period = 120

  launch_template {
    id      = aws_launch_template.app[0].id
    version = "$Latest"
  }

  dynamic "tag" {
    for_each = merge(var.tags, { Name = "${var.name_prefix}-app-instance" })
    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }
}

resource "aws_autoscaling_policy" "scale_on_cpu" {
  count                  = var.enabled ? 1 : 0
  name                   = "${var.name_prefix}-scale-on-cpu"
  autoscaling_group_name = aws_autoscaling_group.app[0].name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 60
  }
}
