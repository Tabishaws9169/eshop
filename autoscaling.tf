# aws launch template

resource "aws_launch_template" "webapp" {
  name_prefix   = "webapp-template-"
  image_id      = "ami-0d172033d1c59b91f"
  instance_type = "t3.micro"
  key_name      = "eric2026_windows"
  vpc_security_group_ids = [
    aws_security_group.instances.id
  ]
  user_data = base64encode(<<-EOF
    #!/bin/bash
    systemctl enable --now docker
    docker start my-shop || docker run -d -p 80:80 --name my-shop simplcommerce/ci-build
  EOF
  )
  block_device_mappings {
    device_name = "/dev/xvda"
    ebs {
      volume_size           = var.disk-size
      volume_type           = "gp3"
      delete_on_termination = true
    }
  }
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "Huma online store - ASG"
    }
  }
}
# aws autoscaling group

resource "aws_autoscaling_group" "webapp" {
  name                      = "webapp-asg"
  min_size                  = 2
  desired_capacity          = 4
  max_size                  = 8
  force_delete              = true # added later because the infrastructure wasn't getting destroyed
  vpc_zone_identifier       = aws_subnet.private-subnets[*].id
  target_group_arns         = [aws_lb_target_group.instances.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.webapp.id
    version = "$Latest"
  }
  tag {
    key                 = "Name"
    value               = "Huma online store - ASG"
    propagate_at_launch = true
  }
}

# autoscaling policy

resource "aws_autoscaling_policy" "webapp_scaling" {
  name                   = "webapp-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.webapp.name

  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = 40
  }
}