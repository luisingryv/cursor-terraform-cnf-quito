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

# Obtener la VPC por defecto de AWS
data "aws_vpc" "default" {
  default = true
}

# Security Group para EC2 (WordPress)
# Permite tráfico HTTP, HTTPS y SSH desde IPs configuradas
resource "aws_security_group" "ec2_sg" {
  name        = "demo-wordpress-ec2-sg"
  description = "Security group para instancia EC2 con WordPress"
  vpc_id      = data.aws_vpc.default.id

  # Regla para HTTP (puerto 80) desde cualquier lugar
  ingress {
    description = "HTTP desde Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regla para HTTPS (puerto 443) desde cualquier lugar
  ingress {
    description = "HTTPS desde Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regla para SSH (puerto 22) solo desde IP configurable
  # ⚠️ IMPORTANTE: En producción, restringe esto a tu IP específica
  ingress {
    description = "SSH desde IP permitida"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip_cidr]
  }

  # Permitir todo el tráfico saliente
  egress {
    description = "Todo el tráfico saliente"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress EC2 Security Group"
  }
}

# Security Group para RDS (MySQL)
# Solo permite conexiones MySQL desde el Security Group de EC2
resource "aws_security_group" "rds_sg" {
  name        = "demo-wordpress-rds-sg"
  description = "Security group para RDS MySQL, solo accesible desde EC2"
  vpc_id      = data.aws_vpc.default.id

  # Regla para MySQL (puerto 3306) solo desde el Security Group de EC2
  # Esto es más seguro que usar CIDR, ya que solo permite conexiones desde EC2
  ingress {
    description     = "MySQL desde EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_sg.id]
  }

  # Permitir todo el tráfico saliente (necesario para RDS)
  egress {
    description = "Todo el tráfico saliente"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress RDS Security Group"
  }
}

