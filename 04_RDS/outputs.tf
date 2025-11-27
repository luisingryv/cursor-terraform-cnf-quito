# Endpoint de la base de datos RDS
output "rds_endpoint" {
  description = "Endpoint de la base de datos RDS MySQL"
  value       = aws_db_instance.wordpress_db.endpoint
}

# Nombre de la base de datos
output "db_name" {
  description = "Nombre de la base de datos"
  value       = aws_db_instance.wordpress_db.db_name
}

# ID de la instancia RDS
output "rds_instance_id" {
  description = "ID de la instancia RDS"
  value       = aws_db_instance.wordpress_db.id
}

