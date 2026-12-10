output "alb_dns_name" {
  description = "The DNS name of the Application Load Balancer"
  value       = aws_lb.webapp-alb.dns_name
}

output "show_avilibility_zones-" {
  value = data.aws_availability_zones.available
}
