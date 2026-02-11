output "trail_arn" {
  description = "ARN of the CloudTrail organization trail."
  value       = aws_cloudtrail.organization.arn
}

output "trail_name" {
  description = "Name of the CloudTrail trail."
  value       = aws_cloudtrail.organization.name
}

output "s3_bucket_id" {
  description = "ID of the S3 bucket used for CloudTrail (if created by module)."
  value       = local.create_bucket ? aws_s3_bucket.trail[0].id : var.s3_bucket_name
}
