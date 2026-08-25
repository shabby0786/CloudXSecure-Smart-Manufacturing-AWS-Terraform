# =====================================================================
# modules/compute/launch-template.tf
# Launch template for application-tier instances: latest Amazon Linux
# 2023 AMI, encrypted root volume, IMDSv2 enforced, no SSH key (SSM
# Session Manager only - see modules/iam/ec2-role.tf).
#
# The user_data below starts a minimal placeholder HTTP server on
# :8080 responding to /health, purely so the ALB target group has
# something to pass health checks against out of the box. Replace
# this with your actual application deployment (container pull,
# systemd service, CodeDeploy agent, etc.) before going to production.
# =====================================================================

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  user_data = <<-EOT
    #!/bin/bash
    set -euo pipefail
    cat <<'PYEOF' > /opt/health_server.py
    import http.server
    class Handler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path == "/health":
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"OK")
            else:
                self.send_response(200)
                self.end_headers()
                self.wfile.write(b"CloudXSecure Smart Manufacturing Platform - placeholder app")
    http.server.HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
    PYEOF
    cat <<'UNITEOF' > /etc/systemd/system/placeholder-app.service
    [Unit]
    Description=CloudXSecure placeholder app
    After=network.target

    [Service]
    ExecStart=/usr/bin/python3 /opt/health_server.py
    Restart=always
    User=nobody

    [Install]
    WantedBy=multi-user.target
    UNITEOF
    systemctl daemon-reload
    systemctl enable --now placeholder-app.service
  EOT
}

resource "aws_launch_template" "app" {
  count         = var.enabled ? 1 : 0
  name_prefix   = "${var.name_prefix}-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  user_data     = base64encode(local.user_data)

  iam_instance_profile {
    name = var.instance_profile_name
  }

  vpc_security_group_ids = [var.app_security_group_id]

  metadata_options {
    http_tokens                 = "required" # IMDSv2 only
    http_put_response_hop_limit = 1
    http_endpoint               = "enabled"
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = 20
      volume_type           = "gp3"
      encrypted             = true
      kms_key_id            = var.kms_key_arn
      delete_on_termination = true
    }
  }

  monitoring {
    enabled = true
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.tags, {
      Name = "${var.name_prefix}-app-instance"
    })
  }

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-app-launch-template"
  })
}
