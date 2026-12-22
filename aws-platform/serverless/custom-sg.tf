module "custom_sg" {
  for_each                  = { for sg in try(local.workspace.custom_sg, []) : sg.name => sg if length(local.workspace.custom_sg) > 0}
  source                    = "./custom-sg"

  name                      = try(each.value.name, null)
  description               = try(each.value.description, "Custom SG for ${each.value.name}")
  vpc_id                    = data.aws_vpc.selected.id
  environment_name          = local.workspace.environment_name

  rules                     = try(each.value.rules, null)
  tags                      = each.value.tags
}
