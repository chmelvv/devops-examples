output "primary_endpoint" {
  value = aws_db_instance.education_db.address
}

output "primary_port" {
  value = aws_db_instance.education_db.port
}

output "replica_endpoint" {
  value = aws_db_instance.education_db_replica.address
}

output "replica_port" {
  value = aws_db_instance.education_db_replica.port
}