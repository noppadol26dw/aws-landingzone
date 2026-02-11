variable "delegated_admin_account_id" {
  description = "Account ID to set as GuardDuty delegated administrator (e.g. security-tooling)."
  type        = string
}

variable "enable_delegated_admin" {
  description = "Set to true to delegate GuardDuty administration to the security account."
  type        = bool
  default     = true
}

variable "auto_enable" {
  description = "Auto-enable GuardDuty for new accounts in the organization."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags for GuardDuty detector."
  type        = map(string)
  default     = {}
}
