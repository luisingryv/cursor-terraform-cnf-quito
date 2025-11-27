variable "aws_region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "my_ip_cidr" {
  description = "CIDR de tu IP para permitir acceso SSH. En producción NO debe ser 0.0.0.0/0"
  type        = string
  default     = "0.0.0.0/0"
  
  # ⚠️ ADVERTENCIA: El valor por defecto permite SSH desde cualquier lugar
  # Para producción, cambia esto a tu IP específica, por ejemplo: "203.0.113.0/32"
}

