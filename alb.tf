# Make Actual Load balancer
resource "aws_lb" "webapp-alb" {
  name               = "web-app-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.sg-alb.id]
  subnets            = aws_subnet.public-subnets[*].id # starts the ALB in 
  # first and then 2nd public subnets
  tags = {
    Name = "webapp-alb"
  }
}
# create a listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.webapp-alb.arn # name of LB with .arn as id
  port              = 80
  protocol          = "HTTP" # must be in caps
  default_action {
    type = "fixed-response"
    fixed_response {
      content_type = "text/plain"
      message_body = "404: page not found"
      status_code  = 404
    }
  }
}
# Create Target Group 
resource "aws_lb_target_group" "instances" {
  name     = "load-balancer-targets" # spaces are not allowed
  port     = 80
  protocol = "HTTP" # must be in caps
  vpc_id   = aws_vpc.h-vpc.id
  health_check {

    enabled             = true
    path                = "/"
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-399"
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 3
    interval            = 15
  }
}
# Attach Targets
# resource "aws_lb_target_group_attachment" "instance" {
#   count            = 4
#   target_group_arn = aws_lb_target_group.instances.arn
#   target_id        = aws_instance.huma[count.index].id
#   port             = 80
# }
# Listener rule
resource "aws_lb_listener_rule" "alb-listener-rule" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 100
  condition {
    path_pattern {
      values = ["*"]
    }
  }
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.instances.arn
  }
}

