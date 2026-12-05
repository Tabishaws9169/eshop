# SG
#security group instances
resource "aws_security_group" "instances" {
  name        = "instance-sec-group"
  description = "allows traffic inbound from alb only"
  vpc_id      = aws_vpc.h-vpc.id


  ingress {
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    description     = "inbound from alb"
    security_groups = [aws_security_group.sg-alb.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "allow outgoing"
  }
}

# SG for ALB
resource "aws_security_group" "sg-alb" {
  name        = "http-in-alb-sg"
  description = "allow http traffic inbound"
  vpc_id      = aws_vpc.h-vpc.id

  #rules
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    description = "inbound web traffic"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    description = "All outbound"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
