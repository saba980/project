packer {
  required_plugins {
    amazon = { source = "github.com/hashicorp/amazon", version = ">= 1.2.0" }
  }
}

variable "ami_name" { type = string }

source "amazon-ebs" "ubuntu" {
  region        = "us-east-1"
  instance_type = "t3.micro"
  ssh_username  = "ubuntu"
  ami_name      = var.ami_name

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"
      root-device-type    = "ebs"
      virtualization-type = "hvm"
    }
    owners      = ["099720109477"]
    most_recent = true
  }
}

build {
  name    = "immutable-nginx"
  sources = ["source.amazon-ebs.ubuntu"]

  # Copy demo app files into the image
  provisioner "file" {
    source      = "../app/"
    destination = "/tmp/app"
  }

  provisioner "shell" {
    inline = [
      "sudo apt-get update -y",
      "sudo apt-get install -y nginx",
      "sudo rm -f /var/www/html/index.nginx-debian.html",
      "sudo cp -r /tmp/app/* /var/www/html/",
      "sudo chown -R www-data:www-data /var/www/html",
      "sudo systemctl enable nginx"
    ]
  }
}
