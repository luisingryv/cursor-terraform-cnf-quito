# IP pública de la instancia EC2
output "ec2_public_ip" {
  description = "IP pública de la instancia EC2 con WordPress"
  value       = aws_instance.wordpress.public_ip
}

# ID de la instancia EC2
output "ec2_instance_id" {
  description = "ID de la instancia EC2"
  value       = aws_instance.wordpress.id
}

# URL pública (si aplica)
output "ec2_public_dns" {
  description = "DNS público de la instancia EC2"
  value       = aws_instance.wordpress.public_dns
}

