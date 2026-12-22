resource "aws_customer_gateway" "transit" {
  for_each = { for vpn in var.vpn_attachments : vpn.name => vpn }

  bgp_asn    = try(each.value.customer_gateway_bgn_asn, 65000)
  ip_address = each.value.customer_gateway_ip
  type       = "ipsec.1"

  tags = {
    Name = "cgw-${each.value.name}"
  }
}

resource "aws_vpn_connection" "transit" {
  for_each = { for vpn in var.vpn_attachments : vpn.name => vpn }

  customer_gateway_id = aws_customer_gateway.transit[each.value.name].id
  transit_gateway_id  = aws_ec2_transit_gateway.this[0].id
  type                = aws_customer_gateway.transit[each.value.name].type
  static_routes_only  = try(each.value.static_routes_only, true) #false para ativar bgp

  lifecycle {
    ignore_changes = [ tunnel2_phase2_integrity_algorithms, tunnel2_phase2_encryption_algorithms, tunnel2_phase2_dh_group_numbers, tunnel2_phase1_integrity_algorithms, tunnel2_phase1_encryption_algorithms, tunnel2_ike_versions, tunnel2_phase1_dh_group_numbers, tunnel1_dpd_timeout_action, tunnel1_dpd_timeout_seconds, tunnel1_ike_versions, tunnel1_phase1_dh_group_numbers, tunnel1_phase1_encryption_algorithms, tunnel1_phase1_integrity_algorithms, tunnel1_phase2_dh_group_numbers, tunnel1_phase2_integrity_algorithms, tunnel1_phase2_encryption_algorithms, tunnel1_startup_action, tunnel2_dpd_timeout_seconds, tunnel2_startup_action, tunnel2_dpd_timeout_action ]
  }
  tags = {
    Name = "vpn-${each.value.name}"
  }
}
