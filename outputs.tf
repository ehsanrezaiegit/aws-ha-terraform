output "vpc_id" {
  value = aws_vpc.ha_vpc.id
}

output "public_subnet_ids" {
  value = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  value = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "dr_bucket_name" {
  value = aws_s3_bucket.dr_backup_bucket.bucket
}

output "app_instance_ids" {
  value = [aws_instance.app_1a.id, aws_instance.app_1b.id]
}
