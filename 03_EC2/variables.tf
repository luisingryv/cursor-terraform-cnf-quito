variable "aws_region" {
  description = "Región de AWS donde se desplegarán los recursos"
  type        = string
  default     = "us-east-1"
}

variable "ec2_instance_type" {
  description = "Tipo de instancia EC2 (recomendado t2.micro para free tier)"
  type        = string
  default     = "t2.micro"
}

variable "ec2_sg_id" {
  description = "ID del Security Group para EC2 (obtenido de 02_SECURITY_GROUPS)"
  type        = string
}

variable "iam_instance_profile_name" {
  description = "Nombre del IAM Instance Profile (obtenido de 01_IAM)"
  type        = string
}

