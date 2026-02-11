# GuardDuty in management account: detector with datasources, optional delegated admin.
# Delegating to the security account lets the security team manage findings without management account access.

resource "aws_guardduty_detector" "primary" {
  enable                       = true
  finding_publishing_frequency = "FIFTEEN_MINUTES"
  tags                         = var.tags

  datasources {
    s3_logs {
      enable = true
    }
    kubernetes {
      audit_logs {
        enable = true
      }
    }
    malware_protection {
      scan_ec2_instance_with_findings {
        ebs_volumes {
          enable = true
        }
      }
    }
  }
}

# Only manage org configuration in management account when not using delegated admin.
# When delegated admin is enabled, the delegated admin account configures org settings (auto_enable, etc.).
resource "aws_guardduty_organization_configuration" "main" {
  count = var.enable_delegated_admin ? 0 : 1

  detector_id = aws_guardduty_detector.primary.id
  auto_enable_organization_members = var.auto_enable ? "NEW" : "NONE"
}

resource "aws_guardduty_organization_admin_account" "delegated" {
  count = var.enable_delegated_admin ? 1 : 0

  admin_account_id = var.delegated_admin_account_id
  depends_on       = [aws_guardduty_detector.primary]
}
