variable "aws_region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "rds_instance_class" {
  description = "Clase de instancia RDS (recomendado db.t3.micro para free tier)"
  type        = string
  default     = "db.t3.micro"
}

variable "db_name" {
  description = "Nombre de la base de datos MySQL"
  type        = string
  default     = "wordpress"
}

variable "db_username" {
  description = "Usuario administrador de la base de datos"
  type        = string
  # No poner default aquí para forzar que se defina explícitamente
}

variable "db_password" {
  description = "Contraseña del usuario administrador de la base de datos"
  type        = string
  sensitive   = true
  # No poner default aquí para forzar que se defina explícitamente
}

variable "rds_sg_id" {
  description = "ID del Security Group para RDS (obtenido de 02_SECURITY_GROUPS)"
  type        = string
}

