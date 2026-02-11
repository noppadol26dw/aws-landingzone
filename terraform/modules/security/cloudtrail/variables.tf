variable "name_prefix" {
  description = "Prefix for trail and bucket names (e.g. ggez)."
  type        = string
  default     = "ggez"
}

variable "s3_bucket_name" {
  description = "Name of the S3 bucket for CloudTrail logs. If empty, a bucket is created."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags for CloudTrail and bucket."
  type        = map(string)
  default     = {}
}
