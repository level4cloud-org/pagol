# resource "aws_guardduty_detector" "member" {
#   count  = local.workspace.guardduty.enabled ? 1 : 0
#   enable = true
# }

# resource "aws_guardduty_invite_accepter" "member" {
#   count  = local.workspace.guardduty.enabled ? 1 : 0
#   detector_id     = aws_guardduty_detector.member[0].id
#   master_account_id = try(local.workspace.guardduty.admin_account_id, aws_guardduty_detector.member[0].id)
# }