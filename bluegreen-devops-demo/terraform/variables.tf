variable "region"             { type = string, default = "us-east-1" }
variable "vpc_id"             { type = string }
variable "public_subnet_ids"  { type = list(string) }

variable "ami_id"             { type = string }
variable "instance_type"      { type = string, default = "t3.micro" }
variable "key_name"           { type = string, default = null } # optional SSH key for instances

# Which color should receive traffic via ALB listener: "blue" or "green"
variable "active_color"       { type = string }
