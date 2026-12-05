data "aws_route53_zone" "main" {
  name         = "bigbytecloud.com"
  private_zone = false
}

resource "aws_route53_record" "eshop" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "eshop.bigbytecloud.com"
  type    = "CNAME"
  ttl     = "300"
  records = [aws_lb.webapp-alb.dns_name]
}