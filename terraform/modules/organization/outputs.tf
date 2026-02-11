output "root_id" {
  description = "Root OU ID."
  value       = local.root_id
}

output "ou_ids" {
  description = "Map of OU logical names to OU IDs."
  value = {
    security       = aws_organizations_organizational_unit.security.id
    infrastructure = aws_organizations_organizational_unit.infrastructure.id
    workloads      = aws_organizations_organizational_unit.workloads.id
    suspended      = aws_organizations_organizational_unit.suspended.id
    production     = aws_organizations_organizational_unit.production.id
    staging        = aws_organizations_organizational_unit.staging.id
    experimental   = aws_organizations_organizational_unit.experimental.id
  }
}

output "account_ids" {
  description = "Map of account names to account IDs."
  value       = { for k, a in aws_organizations_account.accounts : k => a.id }
}

output "accounts" {
  description = "Map of account names to objects with id and arn."
  value = {
    for k, a in aws_organizations_account.accounts : k => {
      id  = a.id
      arn = a.arn
    }
  }
}

output "security_tooling_account_id" {
  description = "Account ID of security-tooling (for GuardDuty delegated admin). Null when create_accounts is false."
  value       = try(aws_organizations_account.accounts["security-tooling"].id, null)
}

output "member_account_ids" {
  description = "List of all member account IDs (excluding management)."
  value       = [for a in aws_organizations_account.accounts : a.id]
}
