output "detector_id" {
  description = "GuardDuty detector ID in the management account."
  value       = aws_guardduty_detector.primary.id
}

output "delegated_admin_account_id" {
  description = "Account ID of the delegated administrator."
  value       = var.delegated_admin_account_id
}
