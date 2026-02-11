variable "management_account_id" {
  description = "Management (root) account ID."
  type        = string
}

variable "account_ids" {
  description = "Map of account names to account IDs (e.g. security-tooling, log-archive, prod-engineering)."
  type        = map(string)
  default     = {}
}

variable "session_duration" {
  description = "SSO session duration (e.g. PT4H, PT8H)."
  type        = string
  default     = "PT4H"
}

variable "identity_store_id" {
  description = "Identity Store ID. If empty, looked up from aws_ssoadmin_instances."
  type        = string
  default     = ""
}

variable "instance_arn" {
  description = "IAM Identity Center instance ARN. If empty, looked up from aws_ssoadmin_instances."
  type        = string
  default     = ""
}

variable "create_demo_users" {
  description = "Create demo users in the built-in directory (for testing). After apply, send password reset from IAM Identity Center console."
  type        = bool
  default     = false
}

variable "demo_users" {
  description = "List of demo users when create_demo_users is true. group_key must be one of: platform_admins, security_team, engineering_leads, engineering_developers, datascience_team, auditors."
  type = list(object({
    display_name = string
    user_name    = string
    email        = string
    group_key    = string
  }))
  default = []
}

variable "tags" {
  description = "Tags for permission set resources."
  type        = map(string)
  default     = {}
}
