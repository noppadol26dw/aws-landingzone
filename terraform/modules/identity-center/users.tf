# Groups in Identity Store. Add users via console, IdP, or aws_identitystore_user (see optional demo below).

resource "aws_identitystore_group" "platform_admins" {
  identity_store_id = local.identity_store_id
  display_name      = "Platform-Admins"
  description       = "Platform administrators with full access to all accounts"
}

resource "aws_identitystore_group" "security_team" {
  identity_store_id = local.identity_store_id
  display_name      = "Security-Team"
  description       = "Security team: admin on security accounts, SecurityAudit on all"
}

resource "aws_identitystore_group" "engineering_leads" {
  identity_store_id = local.identity_store_id
  display_name      = "Engineering-Leads"
  description       = "PowerUser on non-prod, ReadOnly on prod"
}

resource "aws_identitystore_group" "engineering_developers" {
  identity_store_id = local.identity_store_id
  display_name      = "Engineering-Developers"
  description       = "Developer access to dev and sandbox accounts"
}

resource "aws_identitystore_group" "datascience_team" {
  identity_store_id = local.identity_store_id
  display_name      = "DataScience-Team"
  description       = "DataScientist access to prod-data account"
}

resource "aws_identitystore_group" "auditors" {
  identity_store_id = local.identity_store_id
  display_name      = "Auditors"
  description       = "ReadOnly access to all accounts"
}

# Demo users (built-in directory). Set create_demo_users = true and provide demo_users list.
# After apply, go to IAM Identity Center and send password reset to each user.
locals {
  group_id_by_key = {
    platform_admins        = aws_identitystore_group.platform_admins.group_id
    security_team          = aws_identitystore_group.security_team.group_id
    engineering_leads      = aws_identitystore_group.engineering_leads.group_id
    engineering_developers = aws_identitystore_group.engineering_developers.group_id
    datascience_team       = aws_identitystore_group.datascience_team.group_id
    auditors               = aws_identitystore_group.auditors.group_id
  }
  demo_users_list  = var.create_demo_users ? var.demo_users : []
  demo_user_by_name = { for u in local.demo_users_list : u.user_name => u }
}

resource "aws_identitystore_user" "demo" {
  for_each = local.demo_user_by_name

  identity_store_id = local.identity_store_id
  display_name      = each.value.display_name
  user_name         = each.value.user_name

  name {
    given_name  = try(split(" ", each.value.display_name)[0], each.value.user_name)
    family_name = try(split(" ", each.value.display_name)[1], "User")
  }
  emails {
    value   = each.value.email
    primary = true
  }
}

resource "aws_identitystore_group_membership" "demo" {
  for_each = { for i, u in local.demo_users_list : "${u.user_name}-${u.group_key}" => u }

  identity_store_id = local.identity_store_id
  group_id          = local.group_id_by_key[each.value.group_key]
  member_id         = aws_identitystore_user.demo[each.value.user_name].user_id
}
