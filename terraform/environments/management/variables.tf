variable "organization_name" {
  description = "Display name for the AWS Organization (e.g. ggez)."
  type        = string
  default     = "ggez"
}

variable "aws_region" {
  description = "AWS region for org-level resources and IAM Identity Center."
  type        = string
  default     = "us-east-1"
}

variable "create_accounts" {
  description = "Create member accounts. Set false to create OUs only first, then true and apply again."
  type        = bool
  default     = false
}

variable "base_email" {
  description = "Base email for account root addresses; emails generated as yourname+aws-account-key@domain (e.g. yourname+aws-security-tooling@gmail.com). Optional if account_emails or prefix/domain are set."
  type        = string
  default     = ""
}

variable "account_emails" {
  description = "Optional map of account key to email (e.g. security-tooling = \"you+aws-security@gmail.com\"). Overrides base_email when set."
  type        = map(string)
  default     = {}
}

variable "account_email_prefix" {
  description = "Fallback prefix when not using base_email or account_emails (e.g. aws-ggez)."
  type        = string
  default     = ""
}

variable "account_email_domain" {
  description = "Fallback domain when not using base_email or account_emails (e.g. example.com)."
  type        = string
  default     = ""
}

variable "allowed_regions" {
  description = "List of AWS regions allowed by RegionRestriction SCP (e.g. [\"us-east-1\", \"eu-west-1\"]). Empty list = no region restriction."
  type        = list(string)
  default     = []
}

variable "identity_center_region" {
  description = "Region where IAM Identity Center was enabled. Must match the region in the console (e.g. ap-southeast-1). Defaults to aws_region."
  type        = string
  default     = ""
}

variable "enable_identity_center" {
  description = "Deploy IAM Identity Center (SSO). Enable Identity Center in the AWS Console first, then set to true and apply again."
  type        = bool
  default     = false
}

variable "identity_center_instance_arn" {
  description = "IAM Identity Center instance ARN (when enabled manually). Find in Console: IAM Identity Center → Settings → Instance ARN."
  type        = string
  default     = ""
}

variable "identity_center_identity_store_id" {
  description = "IAM Identity Center identity store ID (when enabled manually). Find in Console: IAM Identity Center → Settings → Identity store ID."
  type        = string
  default     = ""
}

variable "create_demo_users" {
  description = "Create demo users in IAM Identity Center (requires enable_identity_center = true). After apply, send password reset from the console."
  type        = bool
  default     = false
}

variable "demo_users" {
  description = "Demo users when create_demo_users is true. group_key: platform_admins, security_team, engineering_leads, engineering_developers, datascience_team, auditors."
  type = list(object({
    display_name = string
    user_name    = string
    email        = string
    group_key    = string
  }))
  default = []
}

variable "identity_center_session_duration" {
  description = "IAM Identity Center session duration (e.g. PT4H, PT8H)."
  type        = string
  default     = "PT4H"
}

variable "cloudtrail_name_prefix" {
  description = "Prefix for CloudTrail trail and bucket names (e.g. ggez)."
  type        = string
  default     = "ggez"
}

variable "guardduty_enable_delegated_admin" {
  description = "Delegate GuardDuty administration to the security account."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to supported resources."
  type        = map(string)
  default     = {}
}
