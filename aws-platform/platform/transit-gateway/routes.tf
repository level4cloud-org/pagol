locals {
  public_route_tables = distinct(flatten([
    for d in var.route_tables_public : [
      for route_table in data.aws_route_tables.public.ids : {
        route_table            = route_table
        destination_cidr_block = d.destination_cidr_block
      }
    ]
  ]))

  private_route_tables = distinct(flatten([
    for d in var.route_tables_private : [
      for route_table in data.aws_route_tables.private.ids : {
        route_table            = route_table
        destination_cidr_block = d.destination_cidr_block
      }
    ]
  ]))

  secure_route_tables = distinct(flatten([
    for d in var.route_tables_secure : [
      for route_table in data.aws_route_tables.secure.ids : {
        route_table            = route_table
        destination_cidr_block = d.destination_cidr_block
      }
    ]
  ]))
}

resource "aws_route" "public" {
  for_each = { for entry in local.public_route_tables : "${entry.route_table}.${entry.destination_cidr_block}" => entry if length(var.route_tables_public) > 0 }

  route_table_id         = each.value.route_table
  destination_cidr_block = each.value.destination_cidr_block
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "private" {
  for_each = { for entry in local.private_route_tables : "${entry.route_table}.${entry.destination_cidr_block}" => entry if length(var.route_tables_private) > 0 }

  route_table_id         = each.value.route_table
  destination_cidr_block = each.value.destination_cidr_block
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}

resource "aws_route" "secure" {
  for_each = { for entry in local.secure_route_tables : "${entry.route_table}.${entry.destination_cidr_block}" => entry if length(var.route_tables_secure) > 0 }

  route_table_id         = each.value.route_table
  destination_cidr_block = each.value.destination_cidr_block
  transit_gateway_id     = data.aws_ec2_transit_gateway.tgw.id
}
