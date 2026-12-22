module "transit-gateway" {
  count  = try(local.workspace.transit-gateway.enabled, false) ? 1 : 0
  source = "./transit-gateway"

  name = "tgw-${local.workspace.account_name}"

  create_tgw                             = try(local.workspace.transit-gateway.create_tgw, false)
  vpc_id                                 = try(module.network[0].vpc_id, "")
  amazon_side_asn                        = 64532
  enable_auto_accept_shared_attachments  = try(local.workspace.transit-gateway.auto_accept_shared_attachments, true)
  enable_mutlicast_support               = false
  enable_default_route_table_association = false
  enable_default_route_table_propagation = false

  tgw_tags = {
    "Name" = "tgw-${local.workspace.account_name}"
  }

  vpc_attachments = {
    default = {
      vpc_id       = try(module.network[0].vpc_id, "")
      subnet_ids   = try(module.network[0].private_subnet_ids, [])
      dns_support  = true
      ipv6_support = false

      # tgw_id = try(local.workspace.transit-gateway.create_tgw, false) ? null : try(local.workspace.transit-gateway.vpc_attachments.tgw_id, "")

      transit_gateway_default_route_table_association = try(local.workspace.transit-gateway.vpc_attachments.default_route_table_association, true)
      transit_gateway_default_route_table_propagation = try(local.workspace.transit-gateway.vpc_attachments.default_route_table_propagation, true)

      # vpc_route_table_ids = try(local.workspace.transit-gateway.create_tgw, false) ? module.network[0].network_public_route_table_id : module.network[0].network_private_route_table_id
      # tgw_destination_cidr = try(local.workspace.transit-gateway.vpc_attachments.tgw_destination_cidr, "")

      tgw_routes = [
        {
          destination_cidr_block = "0.0.0.0/0"
        }
      ]
    }
  }

  tgw_vpc_attachment_tags = {
    "Name" = "tgwa-${local.workspace.account_name}"
  }

  transit_gateway_route_table_id = try(local.workspace.transit-gateway.transit_gateway_route_table_id, null)
  tgw_route_table_tags           = try(local.workspace.transit-gateway.tgw_route_table_tags, {})

  share_tgw                     = try(local.workspace.transit-gateway.share_tgw.share, false)
  ram_name                      = "tgw-${local.workspace.account_name}"
  ram_allow_external_principals = try(local.workspace.transit-gateway.share_tgw.ram_allow_external_principals, false)
  ram_principals                = ["arn:aws:organizations::922692570731:ou/o-8ecwon9a3k/ou-56wi-8gudu9w1"]
  ram_resource_share_arn        = try(local.workspace.transit-gateway.share_tgw.ram_resource_share_arn, "")
  ram_tags                      = try(local.workspace.transit-gateway.share_tgw.ram_tags, {})

  nacls_private = try(local.workspace.transit-gateway.nacls.private, [])
  nacls_secure  = try(local.workspace.transit-gateway.nacls.secure, [])

  route_tables_public  = try(local.workspace.transit-gateway.routes.public, [])
  route_tables_private = try(local.workspace.transit-gateway.routes.private, [])
  route_tables_secure  = try(local.workspace.transit-gateway.routes.secure, [])

  vpn_attachments = try(local.workspace.transit-gateway.vpn_attachments,[])
}
