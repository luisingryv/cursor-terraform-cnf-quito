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

# Obtener la VPC por defecto
data "aws_vpc" "default" {
  default = true
}

# Obtener las subnets públicas de la VPC por defecto
# Necesitamos una subnet pública para que la instancia tenga IP pública
data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# Obtener la primera subnet pública disponible
data "aws_subnet" "default" {
  id = data.aws_subnets.default.ids[0]
}

# Buscar una AMI de WordPress en la región
# Buscamos AMIs públicas que contengan "WordPress" en el nombre
# y que sean propiedad de Amazon o Bitnami (comunes para WordPress)
data "aws_ami" "wordpress" {
  most_recent = true
  owners      = ["amazon", "bitnami", "aws-marketplace"]

  filter {
    name   = "name"
    values = ["*wordpress*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# Instancia EC2 con WordPress
resource "aws_instance" "wordpress" {
  ami                    = data.aws_ami.wordpress.id
  instance_type          = var.ec2_instance_type
  vpc_security_group_ids = [var.ec2_sg_id]
  subnet_id              = data.aws_subnet.default.id
  
  # Habilitar IP pública para acceso desde Internet
  associate_public_ip_address = true
  
  # Asociar el IAM Instance Profile para permisos de CloudWatch y RDS
  iam_instance_profile = var.iam_instance_profile_name

  # User data opcional para configuraciones adicionales al arranque
  # Por ejemplo, instalar plugins o configurar WordPress
  user_data = <<-EOF
              #!/bin/bash
              # Script de inicialización opcional
              # La mayoría de las AMIs de WordPress ya vienen preconfiguradas
              echo "WordPress instance iniciando..."
              EOF

  # Habilitar monitoreo detallado (opcional, puede tener costo adicional)
  monitoring = false

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress Demo Instance"
  }
}

