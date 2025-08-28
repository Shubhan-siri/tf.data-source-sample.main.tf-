provider "aws" {
  region = "ap-south-1" # apni region ke hisaab se badal lena
}

# -------------------- Data Sources --------------------
# Get existing VPC
data "aws_vpc" "my_vpc" {
  filter {
    name   = "tag:Name"
    values = ["vpc-xrlo1kv6"]
  }
}

# Get existing Subnet
data "aws_subnet" "public_subnet" {
  filter {
    name   = "tag:Name"
    values = ["public-subnet-xrlo1kv6"]
  }
}

# Get existing Security Group
data "aws_security_group" "my_sg" {
  filter {
    name   = "tag:Name"
    values = ["web-sg-xrlo1kv6"]
  }
}

# -------------------- EC2 Instance --------------------
resource "aws_instance" "nginx_server" {
  ami           = "ami-0dee22c13ea7a9a67" # Ubuntu 22.04 LTS (ap-south-1)
  instance_type = "t3.micro"
  subnet_id     = data.aws_subnet.public_subnet.id
  vpc_security_group_ids = [data.aws_security_group.my_sg.id]

  associate_public_ip_address = true
  key_name = "shubhan-key" # yaha apna key-pair ka naam dalna

  user_data = <<-EOF
              #!/bin/bash
              apt update -y
              apt install -y nginx
              echo "Hello from Terraform + Nginx 🚀" > /var/www/html/index.html
              systemctl start nginx
              systemctl enable nginx
              EOF

  tags = {
    Name = "nginx-terraform"
  }
}

# -------------------- Outputs --------------------
output "vpc_id" {
  value = data.aws_vpc.my_vpc.id
}

output "subnet_id" {
  value = data.aws_subnet.public_subnet.id
}

output "security_group_id" {
  value = data.aws_security_group.my_sg.id
}

output "ec2_instance_id" {
  value = aws_instance.nginx_server.id
}

output "ec2_public_ip" {
  value = aws_instance.nginx_server.public_ip
}

output "ec2_public_dns" {
  value = aws_instance.nginx_server.public_dns
}
