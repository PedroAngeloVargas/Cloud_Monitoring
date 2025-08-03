resource "aws_s3_bucket" "bucket-backup" {
  bucket = "bucket-backup-minhabucketdebackup"
  region = "us-east-1"

  tags = {
    Name        = "bucket-backup"
    Environment = "DB"
  }
}