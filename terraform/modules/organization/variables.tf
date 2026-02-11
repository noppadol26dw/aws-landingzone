variable "organization_name" {
  description = "Display name for the AWS Organization."
  type        = string
}

variable "create_accounts" {
  description = "Create member accounts. Set to false to create only OUs first, then set true and apply again."
  type        = bool
  default     = false
}

variable "base_email" {
  description = "Base email for account root addresses; emails are generated as base_user+aws-account-key@domain (e.g. yourname+aws-security-tooling@gmail.com)."
  type        = string
  default     = ""
}

variable "account_emails" {
  description = "Optional map of account key to email. When set, overrides base_email generation. Keys must match account names (e.g. security-tooling, log-archive)."
  type        = map(string)
  default     = {}
}

variable "account_email_prefix" {
  description = "Fallback: prefix for account root email when base_email and account_emails are not used (e.g. aws-ggez)."
  type        = string
  default     = ""
}

variable "account_email_domain" {
  description = "Fallback: domain for account root email when base_email and account_emails are not used (e.g. yourdomain.com)."
  type        = string
  default     = ""
}

variable "allowed_regions" {
  description = "List of AWS region IDs allowed by RegionRestriction SCP (e.g. us-east-1, eu-west-1). Empty list disables region restriction."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags for organization account resources."
  type        = map(string)
  default     = {}
}
