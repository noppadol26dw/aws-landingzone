# AWS Landing Zone

Terraform for a multi-account AWS setup with organization name **ggez**: OUs, accounts, SCPs, IAM Identity Center, CloudTrail, and GuardDuty.

## Layout

- `terraform/environments/management/` – run from the management account; calls the modules.
- `terraform/modules/organization/` – OUs, member accounts, SCPs.
- `terraform/modules/identity-center/` – IAM Identity Center: permission sets, groups, account assignments, optional demo users.
- `terraform/modules/security/cloudtrail/` – organization CloudTrail, S3 bucket, KMS encryption.
- `terraform/modules/security/guardduty/` – GuardDuty detector and optional delegated admin.

## Prerequisites

- Terraform >= 1.0.
- AWS credentials for the **management account** with permissions for: Organizations, IAM Identity Center (e.g. `sso:*`, `identitystore:*`), CloudTrail, GuardDuty, S3. The IAM user or role must be allowed to create permission sets, groups, and account assignments.
- IAM Identity Center enabled in the **management account** (Console). Use the Instance ARN and Identity store ID from that same account in `terraform.tfvars`.
- An S3 bucket for Terraform state (see `backend.tf`; S3 only, no DynamoDB).

## Deployment steps

Deploy in this order. Some resources depend on others; Identity Center requires a manual step.

### Phase 1: Foundation

1. Create the management account in AWS (if you do not have one).
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and set at least `base_email` (or `account_emails` / prefix+domain).
3. Create the state S3 bucket. Set `bucket` in `backend.tf` to your bucket name.
4. Run `terraform init`.
5. If the organization already exists (or you see **AlreadyInOrganizationException**), import it. Get the org ID from AWS Console → Organizations:
   ```bash
   terraform import 'module.organization.aws_organizations_organization.this' o-xxxxxxxxxx
   ```
6. Set **`create_accounts = false`**. Run `terraform apply`.  
   This creates the following:

| Resource | Name | Description |
|----------|------|--------------|
| Organization | (existing, imported or created) | Service access (Access Analyzer, CloudTrail, Config, GuardDuty, SSO); policy types SCP, Tag, Backup; feature set ALL |
| OU | Security | Security and compliance accounts |
| OU | Infrastructure | Shared network and services |
| OU | Workloads | Application workload accounts |
| OU | Suspended | Decommissioned accounts |
| OU | Production | Under Workloads |
| OU | Staging | Under Workloads |
| OU | Experimental | Under Workloads |
| SCP | DenyLeaveOrganization | Attached to Root; prevents leaving the org |
| SCP | RegionRestriction | Attached to Root (only if `allowed_regions` is set) |
| SCP | DenyRootUser | Attached to Workloads |
| SCP | DenyPublicS3 | Attached to Workloads |
| SCP | ProtectSecurityServices | Attached to Workloads and Security |
| SCP | SandboxRestrictions | Attached to Experimental |
| SCP | SuspendedDenyAll | Attached to Suspended |
| CloudTrail | `{prefix}-organization-trail` | Org trail, S3 bucket, KMS encryption |
| GuardDuty | Detector + org config | Delegated admin (if enabled), auto-enable for new accounts |

### Phase 2: Enable SSO and Identity Center resources

1. In the AWS Console, open **IAM Identity Center** (in the region you will use, e.g. `ap-southeast-1`) and click **Enable**.  
   This step cannot be done with Terraform.
2. In **IAM Identity Center → Settings**, note the **Instance ARN** and **Identity store ID**. Set them in `terraform.tfvars` as `identity_center_instance_arn` and `identity_center_identity_store_id`. If Identity Center is in a different region than `aws_region`, set **`identity_center_region`** (e.g. `ap-southeast-1`).
3. Set **`enable_identity_center = true`** and run `terraform apply`.  
   Terraform creates the following Identity Center resources:

| Type | Name | Description |
|------|------|--------------|
| Permission set | AdministratorAccess | Full admin; attached to `AdministratorAccess` managed policy |
| Permission set | ReadOnly | Read-only; attached to `ReadOnlyAccess` |
| Permission set | PowerUser | Full access except IAM/Organizations; inline policy |
| Permission set | SecurityAudit | Security audit; attached to `SecurityAudit` |
| Permission set | Developer | Developer access except IAM/Organizations; inline policy |
| Permission set | DataScientist | Data science; attached to `job-function/DataScientist` |
| Identity Store group | Platform-Admins | Platform admins; AdministratorAccess on all accounts |
| Identity Store group | Security-Team | Security team; Administrator on security accounts, SecurityAudit on all |
| Identity Store group | Engineering-Leads | PowerUser on non-prod, ReadOnly on prod |
| Identity Store group | Engineering-Developers | Developer on dev and sandbox |
| Identity Store group | DataScience-Team | DataScientist on prod-data |
| Identity Store group | Auditors | ReadOnly on all accounts |
| Account assignments | (matrix) | Group + permission set + account (management + all member accounts) |

Account assignment create/delete timeouts are 15m / 10m; propagation can be slow when many assignments are created at once.

### Phase 3: Member accounts

1. Set **`create_accounts = true`** in `terraform.tfvars` (keep **`enable_identity_center = true`** if not already set).
2. Run `terraform apply`.  
   This creates the 9 member accounts and assigns them to OUs. Identity Center assignments for these accounts are created by the same apply.

| Resource | Account name | OU |
|----------|--------------|-----|
| Member account | `{org}-security-tooling` | Security |
| Member account | `{org}-log-archive` | Security |
| Member account | `{org}-network-hub` | Infrastructure |
| Member account | `{org}-shared-services` | Infrastructure |
| Member account | `{org}-prod-engineering` | Workloads / Production |
| Member account | `{org}-prod-data` | Workloads / Production |
| Member account | `{org}-dev-engineering` | Workloads / Staging |
| Member account | `{org}-staging-engineering` | Workloads / Staging |
| Member account | `{org}-sandbox-engineering` | Workloads / Experimental |

3. Account creation is asynchronous. If apply fails for GuardDuty or Identity Center, wait a few minutes and run `terraform apply` again.

### Phase 4: Demo users (optional)

1. Set **`create_demo_users = true`** and fill **`demo_users`** with at least one user, for example:
   ```hcl
   demo_users = [
     { display_name = "Platform Admin", user_name = "platform-admin", email = "you+admin@gmail.com", group_key = "platform_admins" },
     { display_name = "Auditor", user_name = "auditor", email = "you+auditor@gmail.com", group_key = "auditors" },
   ]
   ```
   `group_key` must be one of: `platform_admins`, `security_team`, `engineering_leads`, `engineering_developers`, `datascience_team`, `auditors`.
2. Run `terraform apply`.
3. In IAM Identity Center in the console, open **Users** and send a **password reset** email to each demo user.

## What gets created

- **OUs:** Security, Infrastructure, Workloads, Suspended; under Workloads: Production, Staging, Experimental.
- **Accounts:** security-tooling, log-archive, network-hub, shared-services, prod-engineering, prod-data, dev-engineering, staging-engineering, sandbox-engineering.
- **SCPs:** DenyLeaveOrganization (root), RegionRestriction (root, optional), DenyRootUser, DenyPublicS3, ProtectSecurityServices (Workloads + Security), SandboxRestrictions (Experimental), SuspendedDenyAll (Suspended).
- **IAM Identity Center:** Permission sets (AdministratorAccess, ReadOnly, PowerUser, SecurityAudit, Developer, DataScientist), groups, account assignments; optional demo users.
- **CloudTrail:** Organization trail (multi-region), S3 bucket, KMS encryption, event selector for all management events.
- **GuardDuty:** Detector (S3, Kubernetes, malware protection), optional delegated admin (security-tooling).

## Key takeaways

- **Design first.** Plan the OU and account structure before writing Terraform.
- **Use modules.** Keep the code reusable and maintainable.
- **SCPs early.** Guardrails limit risk before workloads are created.
- **Centralize security.** Use dedicated security accounts (e.g. security-tooling) for auditing and GuardDuty.
- **Plan for constraints.** AWS accounts cannot be deleted via Terraform. To recover: remove the account from state (`terraform state rm ...`), move it to the Suspended OU, then close it in the AWS Console.

## Tear-down (terraform destroy)

AWS blocks Terraform from removing member accounts, deleting non-empty OUs, and deleting non-empty S3 buckets. Use this order:

1. **Remove member accounts from state** so Terraform does not try to delete them (AWS rejects removal via API):
   ```bash
   for k in security-tooling log-archive network-hub shared-services prod-engineering prod-data dev-engineering staging-engineering sandbox-engineering; do
     terraform state rm "module.organization.aws_organizations_account.accounts[\"$k\"]"
   done
   ```

2. **Empty the CloudTrail S3 bucket** (management account):
   ```bash
   aws s3 rm s3://ggez-cloudtrail-<MANAGEMENT_ACCOUNT_ID> --recursive
   ```
   Replace the bucket name with the one in your state if different.

3. **Close all member accounts** in AWS (required to delete OUs and the org). In **AWS Console → Organizations → Accounts**, select each member account → **Actions** → **Close account**. Or via CLI:
   ```bash
   for id in <ACCOUNT_ID_1> <ACCOUNT_ID_2> ...; do aws organizations close-account --account-id $id; done
   ```
   Wait until accounts leave the org (status becomes PENDING_CLOSURE; OUs will be empty).

4. Run **`terraform destroy`**. OUs and other resources can now be deleted.

5. **To keep the organization** (e.g. you imported it and only wanted to tear down OUs/accounts): remove the org from state before destroy, or when destroy fails on `OrganizationNotEmptyException`:
   ```bash
   terraform state rm 'module.organization.aws_organizations_organization.this'
   ```

## Adding users (production)

Use the AWS Console (Identity Center → Users) or an external IdP. Groups and account assignments are managed by Terraform; only the user source (directory vs IdP) changes.

## Troubleshooting

| Error | Cause | What to do |
|-------|--------|------------|
| **AccessDeniedException: not authorized to perform sso:CreatePermissionSet** | The IAM user/role running Terraform does not have IAM Identity Center (SSO) permissions. | In the **management account**, attach a policy that allows `sso:*` and `identitystore:*` on the Identity Center instance and store (or use a managed policy such as `AWSIdentityCenterFullAccess` for the management account). Run Terraform with credentials that have these permissions. |
| **ResourceNotFoundException: IdentityStore not present for IdentityStoreId: d-xxxx** | Instance ARN / Identity store ID wrong, or **Identity Center was enabled in a different region** than Terraform uses. | Set `identity_center_region` in `terraform.tfvars` to the region where you enabled Identity Center (e.g. `ap-southeast-1`). Get Instance ARN and Identity store ID from IAM Identity Center → Settings in **that same region** in the management account. |
| **ConstraintViolationException: You have exceeded the allowed number of AWS accounts** | The organization has reached its account quota (default can be as low as 10). | Request a quota increase in Service Quotas (Organizations → Account quota) or reduce the number of accounts: set `create_accounts = false` and remove some accounts from the organization module, or create only a subset of accounts. |
| **ConstraintViolationException: The member account is missing one or more of the prerequisites...** (on destroy) | AWS does not allow removing member accounts via API until they meet standalone-account requirements. | Remove each member account from Terraform state (`terraform state rm 'module.organization.aws_organizations_account.accounts["<key>"]'`). Then in AWS Console → Organizations, move or close accounts. See **Tear-down** above. |
| **Permission set provision not found in AWS account...** / **unexpected state 'FAILED'** (on destroy) | Account was removed or is invalid while Terraform is still managing SSO provisioning. | Remove the affected member accounts from state first (see **Tear-down**), then run `terraform destroy` again. |
| **BucketNotEmpty** (on destroy) | CloudTrail (or other) S3 bucket still has objects. | Empty the bucket: `aws s3 rm s3://<bucket-name> --recursive`, then run destroy again. |
| **OrganizationalUnitNotEmptyException: To delete an organizational unit you must first remove all of its children** | Terraform is trying to delete an OU that still has accounts or child OUs in AWS. | Close all member accounts (Console → Organizations → Close account) so OUs are empty, then run destroy again. |
| **OrganizationNotEmptyException: To delete an organization you must first remove all member accounts** | The organization still has member accounts. | Close every member account (Console → Organizations → Close account). Once all are closed/removed, run destroy again. Or remove the org from state to keep it: `terraform state rm 'module.organization.aws_organizations_organization.this'`. |
