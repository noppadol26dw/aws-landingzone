output "instance_arn" {
  description = "IAM Identity Center instance ARN."
  value       = local.instance_arn
}

output "identity_store_id" {
  description = "Identity Store ID."
  value       = local.identity_store_id
}

output "permission_set_arns" {
  description = "Map of permission set names to ARNs."
  value = {
    AdministratorAccess = aws_ssoadmin_permission_set.administrator.arn
    ReadOnly            = aws_ssoadmin_permission_set.readonly.arn
    PowerUser           = aws_ssoadmin_permission_set.poweruser.arn
    SecurityAudit       = aws_ssoadmin_permission_set.security_audit.arn
    Developer           = aws_ssoadmin_permission_set.developer.arn
    DataScientist       = aws_ssoadmin_permission_set.datascientist.arn
  }
}

output "group_ids" {
  description = "Map of group display names to Identity Store group IDs."
  value = {
    "Platform-Admins"       = aws_identitystore_group.platform_admins.group_id
    "Security-Team"         = aws_identitystore_group.security_team.group_id
    "Engineering-Leads"     = aws_identitystore_group.engineering_leads.group_id
    "Engineering-Developers" = aws_identitystore_group.engineering_developers.group_id
    "DataScience-Team"     = aws_identitystore_group.datascience_team.group_id
    "Auditors"              = aws_identitystore_group.auditors.group_id
  }
}
