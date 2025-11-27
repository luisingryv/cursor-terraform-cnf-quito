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

# Obtener las subnets de la VPC por defecto para el DB subnet group
# RDS necesita al menos 2 subnets en diferentes AZs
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

# Crear DB Subnet Group para RDS
# RDS requiere un subnet group con subnets en al menos 2 Availability Zones
resource "aws_db_subnet_group" "default" {
  name       = "demo-wordpress-db-subnet-group"
  subnet_ids = data.aws_subnets.default.ids

  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress DB Subnet Group"
  }
}

# Instancia RDS MySQL
resource "aws_db_instance" "wordpress_db" {
  identifier = "demo-wordpress-db"

  # Configuración del motor
  engine         = "mysql"
  engine_version = "8.0" # Versión estable de MySQL
  instance_class = var.rds_instance_class

  # Configuración de almacenamiento
  allocated_storage     = 20
  max_allocated_storage = 100 # Auto-scaling hasta 100GB
  storage_type          = "gp3"
  storage_encrypted     = true # Encriptación en reposo (buena práctica)

  # Credenciales de la base de datos
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # Configuración de red
  db_subnet_group_name   = aws_db_subnet_group.default.name
  vpc_security_group_ids = [var.rds_sg_id]
  publicly_accessible    = false # No accesible desde Internet (solo desde EC2)

  # Configuración de backup (deshabilitado para demo, habilitar en producción)
  backup_retention_period = 0
  skip_final_snapshot     = true # Para facilitar destrucción en demo

  # Configuración de mantenimiento
  maintenance_window      = "mon:03:00-mon:04:00"
  backup_window          = "03:00-04:00"

  # Configuración de rendimiento
  performance_insights_enabled = false # Deshabilitado para reducir costos en demo

  # Tags
  tags = {
    Project     = "demo-cursor-terraform"
    Environment = "dev"
    Name        = "WordPress MySQL Database"
  }
}

