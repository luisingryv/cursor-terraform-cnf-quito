# ID del Security Group de EC2
output "ec2_sg_id" {
  description = "ID del Security Group para EC2"
  value       = aws_security_group.ec2_sg.id
}

# ID del Security Group de RDS
output "rds_sg_id" {
  description = "ID del Security Group para RDS"
  value       = aws_security_group.rds_sg.id
}

# ID de la VPC por defecto
output "vpc_id" {
  description = "ID de la VPC por defecto"
  value       = data.aws_vpc.default.id
}

