# Nombre del IAM Role
output "iam_role_name" {
  description = "Nombre del IAM Role para EC2"
  value       = aws_iam_role.ec2_role.name
}

# ARN del IAM Role
output "iam_role_arn" {
  description = "ARN del IAM Role para EC2"
  value       = aws_iam_role.ec2_role.arn
}

# Nombre del Instance Profile (necesario para EC2)
output "iam_instance_profile_name" {
  description = "Nombre del IAM Instance Profile para asociar a EC2"
  value       = aws_iam_instance_profile.ec2_profile.name
}

