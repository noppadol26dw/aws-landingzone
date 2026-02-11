# S3 backend with lockfile-based state locking (no DynamoDB). Create the bucket before first terraform init.
# Replace bucket with your state bucket name. Enable bucket versioning for state recovery.
# terraform {
#   backend "s3" {
#     bucket       = "ggez-terraform-state"
#     key          = "management/terraform.tfstate"
#     region       = "us-east-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }