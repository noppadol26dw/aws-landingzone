data "aws_caller_identity" "current" {}

module "organization" {
  source = "../../modules/organization"

  organization_name    = var.organization_name
  create_accounts      = var.create_accounts
  base_email           = var.base_email
  account_emails       = var.account_emails
  account_email_prefix = var.account_email_prefix
  account_email_domain = var.account_email_domain
  allowed_regions      = var.allowed_regions
  tags                 = var.tags
}

module "identity_center" {
  count  = var.enable_identity_center ? 1 : 0
  source = "../../modules/identity-center"

  providers = {
    aws = aws.identity_center
  }

  management_account_id = data.aws_caller_identity.current.account_id
  account_ids           = module.organization.account_ids
  instance_arn          = var.identity_center_instance_arn
  identity_store_id     = var.identity_center_identity_store_id
  session_duration      = var.identity_center_session_duration
  create_demo_users     = var.create_demo_users
  demo_users            = var.demo_users
  tags                  = var.tags
}

module "cloudtrail" {
  source = "../../modules/security/cloudtrail"

  name_prefix = var.cloudtrail_name_prefix
  tags        = var.tags
}

module "guardduty" {
  source = "../../modules/security/guardduty"

  delegated_admin_account_id = coalesce(module.organization.security_tooling_account_id, data.aws_caller_identity.current.account_id)
  enable_delegated_admin     = var.guardduty_enable_delegated_admin
  auto_enable                = true
  tags                       = var.tags
}
