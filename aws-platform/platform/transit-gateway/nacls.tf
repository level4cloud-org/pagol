locals {
  private_nacl = distinct(flatten([
    for private in var.nacls_private : [
      for nacl in data.aws_network_acls.private.ids : {
        nacl        = nacl
        cidr_block  = private.cidr_block
        rule_number = private.rule_number
        protocol    = try(private.protocol, "tcp")
        from_port   = try(private.from_port, 22)
        to_port     = try(private.to_port, 65535)
      }
    ]
  ]))

  secure_nacl = distinct(flatten([
    for secure in var.nacls_secure : [
      for nacl in data.aws_network_acls.secure.ids : {
        nacl        = nacl
        cidr_block  = secure.cidr_block
        rule_number = secure.rule_number
        protocol    = try(secure.protocol, "tcp")
        from_port   = try(secure.from_port, 22)
        to_port     = try(secure.to_port, 65535)
      }
    ]
  ]))
}

# resource "aws_network_acl_rule" "secure_ingress" {
#   for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number
#   egress         = false
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 0
#   to_port        = 0
# }


resource "aws_network_acl_rule" "secure_ingress" {
  for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

  network_acl_id = each.value.nacl
  rule_number    = each.value.rule_number + 100
  egress         = false
  protocol       = each.value.protocol
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = each.value.from_port
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "secure_egress" {
  for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

  network_acl_id = each.value.nacl
  rule_number    = each.value.rule_number + 100
  egress         = true
  protocol       = each.value.protocol
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = each.value.from_port
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "private_ingress" {
  for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

  network_acl_id = each.value.nacl
  rule_number    = each.value.rule_number + 100
  egress         = false
  protocol       = each.value.protocol
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = each.value.from_port
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "private_egress" {
  for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

  network_acl_id = each.value.nacl
  rule_number    = each.value.rule_number + 100
  egress         = true
  protocol       = each.value.protocol
  rule_action    = "allow"
  cidr_block     = each.value.cidr_block
  from_port      = each.value.from_port
  to_port        = each.value.to_port
}
# resource "aws_network_acl_rule" "secure_ingress_udp" {
#   for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number + 200
#   egress         = false
#   protocol       = "udp"
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = try(each.value.from_port, 22)
#   to_port        = try(each.value.to_port, 65535)
# }

# resource "aws_network_acl_rule" "private_ingress" {
#   for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number
#   egress         = false
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 0
#   to_port        = 0
# }



# resource "aws_network_acl_rule" "private_ingress_udp" {
#   for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number +  400
#   egress         = false
#   protocol       = "udp"
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = try(each.value.from_port, 22)
#   to_port        = try(each.value.to_port, 65535)
# }

##############################EGRESS################################################################

# resource "aws_network_acl_rule" "secure_egress" {
#   for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number
#   egress         = true
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 0
#   to_port        = 0
# }





# resource "aws_network_acl_rule" "secure_egress_udp" {
#   for_each = { for entry in local.secure_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_secure) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number + 600
#   egress         = true
#   protocol       = "udp"
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 22
#   to_port        = 65535
# }


# resource "aws_network_acl_rule" "private_egress" {
#   for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number
#   egress         = true
#   protocol       = -1
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 0
#   to_port        = 0
# }




# resource "aws_network_acl_rule" "private_egress_udp" {
#   for_each = { for entry in local.private_nacl : "${entry.nacl}.${entry.cidr_block}.${entry.rule_number}" => entry if length(var.nacls_private) > 0 }

#   network_acl_id = each.value.nacl
#   rule_number    = each.value.rule_number + 800
#   egress         = true
#   protocol       = "udp"
#   rule_action    = "allow"
#   cidr_block     = each.value.cidr_block
#   from_port      = 22
#   to_port        = 65535
# }