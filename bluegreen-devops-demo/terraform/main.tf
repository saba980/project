terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = ">= 5.0" }
  }
}

provider "aws" {
  region = var.region
}

resource "aws_security_group" "web_sg" {
  name        = "bg-web-sg"
  description = "Allow HTTP"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Launch templates
resource "aws_launch_template" "blue" {
  name_prefix               = "blue-"
  image_id                  = var.ami_id
  instance_type             = var.instance_type
  key_name                  = var.key_name
  vpc_security_group_ids    = [aws_security_group.web_sg.id]
  user_data = base64encode("#!/bin/bash
systemctl start nginx
")
}

resource "aws_launch_template" "green" {
  name_prefix               = "green-"
  image_id                  = var.ami_id
  instance_type             = var.instance_type
  key_name                  = var.key_name
  vpc_security_group_ids    = [aws_security_group.web_sg.id]
  user_data = base64encode("#!/bin/bash
systemctl start nginx
")
}

# Target groups
resource "aws_lb_target_group" "blue" {
  name     = "tg-blue"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

resource "aws_lb_target_group" "green" {
  name     = "tg-green"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"
    matcher             = "200"
    interval            = 10
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

# ALB
resource "aws_lb" "app" {
  name               = "bg-alb"
  load_balancer_type = "application"
  subnets            = var.public_subnet_ids
  security_groups    = [aws_security_group.web_sg.id]
}

# Decide which TG is active
locals {
  active_tg_arn = var.active_color == "green" ? aws_lb_target_group.green.arn : aws_lb_target_group.blue.arn
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = local.active_tg_arn
  }
}

# ASGs
resource "aws_autoscaling_group" "blue" {
  name                      = "asg-blue"
  desired_capacity          = 1
  max_size                  = 2
  min_size                  = 1
  vpc_zone_identifier       = var.public_subnet_ids
  health_check_type         = "ELB"
  target_group_arns         = [aws_lb_target_group.blue.arn]

  launch_template { id = aws_launch_template.blue.id }
  lifecycle { create_before_destroy = true }
}

resource "aws_autoscaling_group" "green" {
  name                      = "asg-green"
  desired_capacity          = 0
  max_size                  = 2
  min_size                  = 0
  vpc_zone_identifier       = var.public_subnet_ids
  health_check_type         = "ELB"
  target_group_arns         = [aws_lb_target_group.green.arn]

  launch_template { id = aws_launch_template.green.id }
  lifecycle { create_before_destroy = true }
}
