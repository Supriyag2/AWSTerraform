data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_security_group" "nginx" {
  name_prefix = "nginx-"
  description = "Allow HTTP from anywhere and SSH from the configured IPv4 CIDR."
  vpc_id      = aws_vpc.vpc3.id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH from configured CIDR"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_allowed_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.vpcname}-nginx"
  }
}

resource "aws_instance" "nginx" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.subnet1.id
  vpc_security_group_ids      = [aws_security_group.nginx.id]
  key_name                    = var.ec2_key_pair
  associate_public_ip_address = true
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    set -eux
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -y
    apt-get install -y nginx
    systemctl enable --now nginx
    cat > /var/www/html/index.nginx-debian.html <<'HTML'
    <!doctype html>
    <html lang="en">
      <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>Terraform Nginx Server</title>
      </head>
      <body>
        <h1>Nginx is running</h1>
        <p>This custom page was deployed on AWS with Terraform.</p>
      </body>
    </html>
    HTML
  EOF

  metadata_options {
    http_tokens = "required"
  }

  tags = {
    Name = "${var.vpcname}-nginx"
  }
}

output "nginx_url" {
  description = "Public URL for the Nginx server."
  value       = "http://${aws_instance.nginx.public_ip}"
}

output "nginx_public_ip" {
  description = "Public IPv4 address of the Nginx server."
  value       = aws_instance.nginx.public_ip
}
