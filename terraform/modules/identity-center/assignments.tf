# Access matrix: group + permission set + account. Keys use account_name (known at plan time); account_id is looked up in the resource.

locals {
  # Use account names so for_each keys are known at plan time. keys(var.account_ids) is known even when values are not.
  all_account_names       = concat(["management"], keys(var.account_ids))
  security_account_names  = [for n in ["security-tooling", "log-archive"] : n if contains(keys(var.account_ids), n)]
  nonprod_account_names   = [for n in ["dev-engineering", "staging-engineering", "sandbox-engineering"] : n if contains(keys(var.account_ids), n)]
  prod_account_names      = [for n in ["prod-engineering", "prod-data"] : n if contains(keys(var.account_ids), n)]
  dev_sandbox_account_names = [for n in ["dev-engineering", "sandbox-engineering"] : n if contains(keys(var.account_ids), n)]
  prod_data_account_names = [for n in ["prod-data"] : n if contains(keys(var.account_ids), n)]

  group_ids = {
    platform_admins        = aws_identitystore_group.platform_admins.group_id
    security_team         = aws_identitystore_group.security_team.group_id
    engineering_leads      = aws_identitystore_group.engineering_leads.group_id
    engineering_developers = aws_identitystore_group.engineering_developers.group_id
    datascience_team       = aws_identitystore_group.datascience_team.group_id
    auditors               = aws_identitystore_group.auditors.group_id
  }
  permission_set_arns = {
    administrator  = aws_ssoadmin_permission_set.administrator.arn
    readonly       = aws_ssoadmin_permission_set.readonly.arn
    poweruser      = aws_ssoadmin_permission_set.poweruser.arn
    security_audit = aws_ssoadmin_permission_set.security_audit.arn
    developer      = aws_ssoadmin_permission_set.developer.arn
    datascientist  = aws_ssoadmin_permission_set.datascientist.arn
  }

  # Flat list: { group, permission_set, account_name }. Key is static so for_each is known at plan time.
  assignment_list = concat(
    [for an in local.all_account_names : { group = "platform_admins", permission_set = "administrator", account_name = an }],
    [for an in local.security_account_names : { group = "security_team", permission_set = "administrator", account_name = an }],
    [for an in local.all_account_names : { group = "security_team", permission_set = "security_audit", account_name = an }],
    [for an in local.nonprod_account_names : { group = "engineering_leads", permission_set = "poweruser", account_name = an }],
    [for an in local.prod_account_names : { group = "engineering_leads", permission_set = "readonly", account_name = an }],
    [for an in local.dev_sandbox_account_names : { group = "engineering_developers", permission_set = "developer", account_name = an }],
    [for an in local.prod_data_account_names : { group = "datascience_team", permission_set = "datascientist", account_name = an }],
    [for an in local.all_account_names : { group = "auditors", permission_set = "readonly", account_name = an }]
  )
  assignment_map = { for a in local.assignment_list : "${a.group}-${a.permission_set}-${a.account_name}" => a }
}

locals {
  account_id_by_name = merge(
    { "management" = var.management_account_id },
    var.account_ids
  )
}

resource "aws_ssoadmin_account_assignment" "matrix" {
  for_each = local.assignment_map

  instance_arn       = local.instance_arn
  permission_set_arn = local.permission_set_arns[each.value.permission_set]
  principal_id       = local.group_ids[each.value.group]
  principal_type     = "GROUP"
  target_id          = local.account_id_by_name[each.value.account_name]
  target_type        = "AWS_ACCOUNT"

  timeouts {
    create = "15m"
    delete = "10m"
  }
}
