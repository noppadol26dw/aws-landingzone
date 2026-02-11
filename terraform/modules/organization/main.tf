# Organization: enable service access and policy types. If the org already exists, import it.
# terraform import 'module.organization.aws_organizations_organization.this' o-xxxxxxxxxx
resource "aws_organizations_organization" "this" {
  aws_service_access_principals = [
    "access-analyzer.amazonaws.com",
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "guardduty.amazonaws.com",
    "sso.amazonaws.com",
  ]

  enabled_policy_types = [
    "SERVICE_CONTROL_POLICY",
    "TAG_POLICY",
    "BACKUP_POLICY",
  ]

  feature_set = "ALL"
}

locals {
  root_id = aws_organizations_organization.this.roots[0].id
}

# Top-level OUs under root
resource "aws_organizations_organizational_unit" "security" {
  name      = "Security"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = {
    Description = "Security and compliance accounts"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organizational_unit" "infrastructure" {
  name      = "Infrastructure"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = {
    Description = "Shared network and services"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organizational_unit" "workloads" {
  name      = "Workloads"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = {
    Description = "Application workload accounts"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organizational_unit" "suspended" {
  name      = "Suspended"
  parent_id = aws_organizations_organization.this.roots[0].id

  tags = {
    Description = "Decommissioned accounts"
    ManagedBy   = "terraform"
  }
}

# Nested OUs under Workloads
resource "aws_organizations_organizational_unit" "production" {
  name      = "Production"
  parent_id = aws_organizations_organizational_unit.workloads.id

  tags = {
    Description = "Production workloads"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organizational_unit" "staging" {
  name      = "Staging"
  parent_id = aws_organizations_organizational_unit.workloads.id

  tags = {
    Description = "Staging and dev workloads"
    ManagedBy   = "terraform"
  }
}

resource "aws_organizations_organizational_unit" "experimental" {
  name      = "Experimental"
  parent_id = aws_organizations_organizational_unit.workloads.id

  tags = {
    Description = "Sandbox and experimental"
    ManagedBy   = "terraform"
  }
}

# Account definitions: name -> parent OU
locals {
  accounts = {
    "security-tooling"    = aws_organizations_organizational_unit.security.id
    "log-archive"         = aws_organizations_organizational_unit.security.id
    "network-hub"         = aws_organizations_organizational_unit.infrastructure.id
    "shared-services"     = aws_organizations_organizational_unit.infrastructure.id
    "prod-engineering"    = aws_organizations_organizational_unit.production.id
    "prod-data"           = aws_organizations_organizational_unit.production.id
    "dev-engineering"     = aws_organizations_organizational_unit.staging.id
    "staging-engineering" = aws_organizations_organizational_unit.staging.id
    "sandbox-engineering" = aws_organizations_organizational_unit.experimental.id
  }
}

# Email: account_emails map, or generated from base_email (+alias), or prefix@domain fallback
locals {
  email_parts  = var.base_email != "" ? split("@", var.base_email) : []
  email_user   = length(local.email_parts) > 0 ? local.email_parts[0] : ""
  email_domain = length(local.email_parts) > 0 ? local.email_parts[1] : ""

  generated_emails = var.base_email != "" ? {
    for k, _ in local.accounts : k => "${local.email_user}+aws-${k}@${local.email_domain}"
  } : {}

  account_emails = length(var.account_emails) > 0 ? var.account_emails : (
    var.base_email != "" ? local.generated_emails : {
      for k, _ in local.accounts : k => "${var.account_email_prefix}-${k}@${var.account_email_domain}"
    }
  )
}

# Member accounts. Set create_accounts = false to create OUs only first; then set true to create accounts.
# Accounts cannot be deleted via Terraform — close them manually in the AWS Console if needed.
resource "aws_organizations_account" "accounts" {
  for_each = var.create_accounts ? local.accounts : {}

  name      = "${var.organization_name}-${each.key}"
  email     = local.account_emails[each.key]
  parent_id = each.value

  iam_user_access_to_billing = "DENY"
  role_name                  = "OrganizationAccountAccessRole"

  lifecycle {
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}
