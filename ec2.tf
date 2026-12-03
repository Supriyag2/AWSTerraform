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
        <title>Little Space Explorer</title>
        <style>
          :root {
            color-scheme: dark;
            font-family: system-ui, sans-serif;
          }
          * { box-sizing: border-box; }
          body {
            min-height: 100vh;
            margin: 0;
            display: grid;
            place-items: center;
            padding: 24px;
            color: #f5f3ff;
            background:
              radial-gradient(circle at 15% 20%, #7c3aed 0, transparent 32%),
              radial-gradient(circle at 85% 80%, #0891b2 0, transparent 30%),
              #111827;
          }
          main {
            width: min(100%, 680px);
            padding: clamp(28px, 7vw, 56px);
            border: 1px solid rgb(255 255 255 / 18%);
            border-radius: 28px;
            background: rgb(17 24 39 / 78%);
            box-shadow: 0 24px 80px rgb(0 0 0 / 35%);
            text-align: center;
          }
          .planet { font-size: 4rem; }
          h1 { margin: 12px 0; font-size: clamp(2rem, 7vw, 3.5rem); }
          p { color: #cbd5e1; line-height: 1.7; }
          button {
            margin-top: 16px;
            padding: 13px 20px;
            border: 0;
            border-radius: 999px;
            color: #111827;
            background: #a5f3fc;
            font: inherit;
            font-weight: 700;
            cursor: pointer;
          }
          button:hover { background: #67e8f9; }
          #fact { min-height: 3.4em; margin-top: 20px; }
          footer { margin-top: 32px; color: #94a3b8; font-size: .9rem; }
        </style>
      </head>
      <body>
        <main>
          <div class="planet" aria-hidden="true">🪐</div>
          <h1>Little Space Explorer</h1>
          <p>Welcome, traveler! Your tiny corner of the internet is running on Nginx in AWS.</p>
          <button type="button" onclick="showFact()">Discover a space fact</button>
          <p id="fact" aria-live="polite">Ready for launch?</p>
          <footer>Built with curiosity and Terraform</footer>
        </main>
        <script>
          const facts = [
            "A day on Venus is longer than its year.",
            "Saturn could float in water because it is less dense than water.",
            "Sunlight takes about eight minutes to reach Earth.",
            "There are more stars in the universe than grains of sand on Earth."
          ];
          function showFact() {
            document.getElementById("fact").textContent =
              facts[Math.floor(Math.random() * facts.length)];
          }
        </script>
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
