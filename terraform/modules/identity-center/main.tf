data "aws_ssoadmin_instances" "main" {}

locals {
  # When Identity Center is enabled manually, pass instance_arn and identity_store_id. Otherwise data source is used (try() avoids empty list index error).
  instance_arn      = coalesce(trimspace(var.instance_arn) != "" ? var.instance_arn : null, try(tolist(data.aws_ssoadmin_instances.main.arns)[0], null))
  identity_store_id = coalesce(trimspace(var.identity_store_id) != "" ? var.identity_store_id : null, try(tolist(data.aws_ssoadmin_instances.main.identity_store_ids)[0], null))
  session_duration  = var.session_duration
}

# --- Permission Sets ---

resource "aws_ssoadmin_permission_set" "administrator" {
  name             = "AdministratorAccess"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Full administrator access"
}

resource "aws_ssoadmin_managed_policy_attachment" "administrator" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.administrator.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_ssoadmin_permission_set" "readonly" {
  name             = "ReadOnly"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Read-only access"
}

resource "aws_ssoadmin_managed_policy_attachment" "readonly" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.readonly.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_ssoadmin_permission_set" "poweruser" {
  name             = "PowerUser"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Power user without IAM or Organizations"
}

resource "aws_ssoadmin_permission_set_inline_policy" "poweruser" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.poweruser.arn
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "*", Resource = "*" },
      { Effect = "Deny", Action = ["iam:*", "organizations:*"], Resource = "*" }
    ]
  })
}

resource "aws_ssoadmin_permission_set" "security_audit" {
  name             = "SecurityAudit"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Security audit and view-only security findings"
}

resource "aws_ssoadmin_managed_policy_attachment" "security_audit" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.security_audit.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "aws_ssoadmin_permission_set" "developer" {
  name             = "Developer"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Developer access without IAM or Organizations"
}

resource "aws_ssoadmin_permission_set_inline_policy" "developer" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.developer.arn
  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Effect = "Allow", Action = "*", Resource = "*" },
      { Effect = "Deny", Action = ["iam:*", "organizations:*"], Resource = "*" }
    ]
  })
}

resource "aws_ssoadmin_permission_set" "datascientist" {
  name             = "DataScientist"
  instance_arn     = local.instance_arn
  session_duration = local.session_duration
  description      = "Data science and analytics (SageMaker, EMR, Redshift, etc.)"
}

resource "aws_ssoadmin_managed_policy_attachment" "datascientist" {
  instance_arn       = local.instance_arn
  permission_set_arn = aws_ssoadmin_permission_set.datascientist.arn
  managed_policy_arn = "arn:aws:iam::aws:policy/job-function/DataScientist"
}
