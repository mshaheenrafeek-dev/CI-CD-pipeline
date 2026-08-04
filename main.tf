terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# 1. Key Pair Definition
resource "aws_key_pair" "deployer" {
  key_name   = "devops-lab-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

# 2. VPC Reference
data "aws_vpc" "default" {
  default = true
}

# 3. Security Group (Port 5000 for App, Port 22 for SSH)
resource "aws_security_group" "web_sg" {
  name        = "devops-lab-sg"
  description = "Allow inbound web and SSH traffic"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 22
    to_port     = 22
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

# 4. IAM Role & Instance Profile for EC2 to Access ECR
resource "aws_iam_role" "ec2_ecr_role" {
  name = "ec2_ecr_read_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecr_read_only" {
  role       = aws_iam_role.ec2_ecr_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "ec2_ecr_profile"
  role = aws_iam_role.ec2_ecr_role.name
}

# 5. EC2 Instance Provisioning
resource "aws_instance" "devops_lab_ec2" {
  ami                  = "ami-04e5276ebb8451442" # Official Ubuntu 22.04 LTS (us-east-1)
  instance_type        = "t2.micro"
  key_name             = aws_key_pair.deployer.key_name
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  root_block_device {
    volume_size           = 8
    delete_on_termination = true
  }

  tags = {
    Name = "devops-lab-instance"
  }
}

# 6. ECR Repository Creation
resource "aws_ecr_repository" "devops_lab" {
  name                 = "devops-lab-app"
  force_delete         = true
  image_tag_mutability = "MUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}

# Outputs
output "ecr_repository_url" {
  value       = aws_ecr_repository.devops_lab.repository_url
  description = "URL of the created ECR Repository"
}

output "ec2_public_ip" {
  value       = aws_instance.devops_lab_ec2.public_ip
  description = "Public IP address of the EC2 instance"
}

