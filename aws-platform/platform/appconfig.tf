module "appconfig" {
  for_each    = { for appconfig in local.workspace.appconfig : appconfig.name => appconfig }
  source  = "./terraform-aws-appconfig"

  name                      = each.value.name
  description               = each.value.description
  environments              = each.value.environments
  confprofiles_featureflags = each.value.confprofiles_featureflags

  tags = {
    Terraform = "true"
  }
}