# Configuración del proveedor AWS
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# IAM Role para EC2
# Este role permite a la instancia EC2 escribir logs en CloudWatch
# y leer información de RDS (útil para monitoreo y troubleshooting)
resource "aws_iam_role" "ec2_role" {
  name = "demo-wordpress-ec2-role"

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

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress EC2 Role"
  }
}

# Política para permitir escribir logs en CloudWatch
resource "aws_iam_role_policy" "cloudwatch_logs" {
  name = "cloudwatch-logs-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

# Política para permitir lectura de información de RDS
# Útil para monitoreo y troubleshooting en la demo
resource "aws_iam_role_policy" "rds_readonly" {
  name = "rds-readonly-policy"
  role = aws_iam_role.ec2_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "rds:DescribeDBInstances",
          "rds:DescribeDBClusters",
          "rds:ListTagsForResource"
        ]
        Resource = "*"
      }
    ]
  })
}

# Instance Profile para asociar el role a la instancia EC2
# El instance profile es necesario para que EC2 pueda usar el role
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "demo-wordpress-ec2-profile"
  role = aws_iam_role.ec2_role.name

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress EC2 Instance Profile"
  }
}

