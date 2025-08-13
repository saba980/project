output "alb_dns" {
  value = aws_lb.app.dns_name
}

output "blue_tg" {
  value = aws_lb_target_group.blue.arn
}

output "green_tg" {
  value = aws_lb_target_group.green.arn
}
