resource "aws_s3_bucket" "dr_backup_bucket" {
  bucket = "ha-dr-backup-bucket-localstack"

  tags = {
    Name = "ha-dr-backup"
    Role = "DisasterRecovery"
  }
}

resource "aws_s3_bucket_versioning" "dr_backup_versioning" {
  bucket = aws_s3_bucket.dr_backup_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
