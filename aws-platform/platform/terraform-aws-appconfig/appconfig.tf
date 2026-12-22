resource "aws_appconfig_application" "default" {
  count = var.create ? 1 : 0

  name        = var.name
  description = var.description

  tags        = var.tags
}

resource "aws_appconfig_environment" "default" {
  for_each        = { for environment in var.environments : environment.name => environment }

  name            = each.value.name
  description     = each.value.description
  application_id  = aws_appconfig_application.default[0].id

  tags = merge(var.tags, lookup(each.value, "tags", {}))
}

resource "aws_appconfig_configuration_profile" "default" {
  # count = var.create ? 1 : 0
  for_each = { for confprofile_featureflag in var.confprofiles_featureflags : confprofile_featureflag.name => confprofile_featureflag }

  application_id  = aws_appconfig_application.default[0].id
  description     = each.value.description
  name            = each.value.name
  location_uri    = var.config_profile_location_uri
  type            = "AWS.AppConfig.FeatureFlags"
  lifecycle {
    create_before_destroy = false
  }

  tags = merge(var.tags, var.config_profile_tags)
}

resource "aws_appconfig_hosted_configuration_version" "default" {
  for_each = { for hostedconfversion in var.confprofiles_featureflags : hostedconfversion.name => hostedconfversion if length(try(var.confprofiles_featureflags, [])) > 0 }
  
  application_id            = aws_appconfig_application.default[0].id
  configuration_profile_id  = aws_appconfig_configuration_profile.default[each.value.name].configuration_profile_id
  description               = each.value.description
  content_type              = "application/json"
  content                   = jsonencode(each.value.hostedconfversion)

  lifecycle {
    create_before_destroy = false
    ignore_changes = [content]
  }
}

resource "aws_appconfig_deployment_strategy" "default" {
  count = var.create && var.create_deployment_strategy ? 1 : 0

  name        = coalesce(var.deployment_strategy_name, var.name)
  description = coalesce(var.deployment_strategy_description, var.description)

  deployment_duration_in_minutes = var.deployment_strategy_deployment_duration_in_minutes
  final_bake_time_in_minutes     = var.deployment_strategy_final_bake_time_in_minutes
  growth_factor                  = var.deployment_strategy_growth_factor
  growth_type                    = var.deployment_strategy_growth_type
  replicate_to                   = var.deployment_strategy_replicate_to

  tags = merge(var.tags, var.deployment_strategy_tags)
}