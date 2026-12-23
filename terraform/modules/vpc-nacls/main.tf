resource "aws_network_acl" "general-public" {
  #checkov:skip=CKV2_AWS_1:These are attached to a subnet and a vpc
  vpc_id     = data.aws_vpc.current.id
  subnet_ids = local.public_subnet_ids
  tags = merge(
    { "Name" = format("%s-public-nacl", var.tags_prefix) },
    var.tags
  )
}
resource "aws_network_acl" "general-private" {
  #checkov:skip=CKV2_AWS_1:These are attached to a subnet and a vpc
  vpc_id     = data.aws_vpc.current.id
  subnet_ids = local.private_subnet_ids
  tags = merge(
    { "Name" = format("%s-private-nacl", var.tags_prefix) },
    var.tags
  )
}
resource "aws_network_acl" "general-data" {
  #checkov:skip=CKV2_AWS_1:These are attached to a subnet and a vpc
  vpc_id     = data.aws_vpc.current.id
  subnet_ids = local.data_subnet_ids
  tags = merge(
    { "Name" = format("%s-data-nacl", var.tags_prefix) },
    var.tags
  )
}
resource "aws_network_acl" "protected" {
  #checkov:skip=CKV2_AWS_1:These are attached to a subnet and a vpc
  vpc_id     = data.aws_vpc.current.id
  subnet_ids = local.protected_subnet_ids
  tags = merge(
    { "Name" = format("%s-protected-nacl", var.tags_prefix) },
    var.tags
  )
}


resource "aws_network_acl_rule" "data_subnet_static_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  #checkov:skip=CKV_AWS_231:Allow ingress from 0.0.0.0:0 to port 3389 required
  for_each       = local.static_acl_rules
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port != null ? each.value.from_port : null
  network_acl_id = aws_network_acl.general-data.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port != null ? each.value.to_port : null
}


resource "aws_network_acl_rule" "private_subnet_static_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  #checkov:skip=CKV_AWS_231:Allow ingress from 0.0.0.0:0 to port 3389 required
  for_each       = local.static_acl_rules
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port != null ? each.value.from_port : null
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port != null ? each.value.to_port : null
}


resource "aws_network_acl_rule" "public_subnet_static_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  #checkov:skip=CKV_AWS_231:Allow ingress from 0.0.0.0:0 to port 3389 required
  for_each       = local.static_acl_rules
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port != null ? each.value.from_port : null
  network_acl_id = aws_network_acl.general-public.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port != null ? each.value.to_port : null
}

resource "aws_network_acl_rule" "public_subnet_blocked_ips" {
  for_each = {
    "159.26.119.67/32"  = 100
    "18.168.1.44/32"    = 101
    "52.56.214.195/32"  = 102
    "13.42.111.82/32"   = 103
    "35.177.145.184/32" = 104
    "13.230.30.133/32"  = 105
  }

  network_acl_id = aws_network_acl.general-public.id
  rule_number    = each.value
  egress         = false
  protocol       = "-1"
  rule_action    = "deny"
  cidr_block     = each.key
}


resource "aws_network_acl_rule" "public_subnet_internet_access_rules" {
  #checkov:skip=CKV_AWS_231:Verified - these rules are reasonable
  for_each       = local.public_access_acl_rules
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-public.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "protected_subnet_vpc_access_rules" {
  for_each       = local.endpoint_access_rules
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.protected.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

# Data subnet dynamic rules
resource "aws_network_acl_rule" "data_subnet_dynamic_vpc_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-data.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "data_subnet_dynamic_vpc_egress_rules" {
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-data.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "data_subnet_dynamic_range_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-data.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}

resource "aws_network_acl_rule" "data_subnet_dynamic_range_egress_rules" {
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-data.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}

# Private subnet dynamic rules
resource "aws_network_acl_rule" "private_subnet_dynamic_vpc_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-private.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "private_subnet_dynamic_vpc_egress_rules" {
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-private.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "private_subnet_dynamic_range_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-private.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}

resource "aws_network_acl_rule" "private_subnet_dynamic_range_egress_rules" {
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-private.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}

# Public subnet dynamic rules
resource "aws_network_acl_rule" "public_subnet_dynamic_vpc_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-public.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "public_subnet_dynamic_vpc_egress_rules" {
  for_each       = { for i, v in local.external_vpc_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-public.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 2000
}

resource "aws_network_acl_rule" "public_subnet_dynamic_range_ingress_rules" {
  #checkov:skip=CKV_AWS_352:Verified - these rules are reasonable
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = false
  network_acl_id = aws_network_acl.general-public.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}

resource "aws_network_acl_rule" "public_subnet_dynamic_range_egress_rules" {
  for_each       = { for i, v in local.external_range_cidrs : i => v }
  cidr_block     = each.value.cidr_block
  egress         = true
  network_acl_id = aws_network_acl.general-public.id
  protocol       = "-1"
  rule_action    = "allow"
  rule_number    = (each.key * 100) + 6000
}
resource "aws_network_acl_rule" "laa_ssh_rules" {
  for_each       = local.laa_ssh_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "laa_custom_tcp_rules" {
  for_each       = local.laa_custom_tcp_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "laa_workspaces_tcp_rules_general_private" {
  for_each   = local.laa_workspaces_rules_to_apply
  cidr_block = each.value.cidr_block
  egress     = each.value.egress
  from_port  = each.value.from_port
  network_acl_id = {
    "general-private" = aws_network_acl.general-private.id
    "general-data"    = aws_network_acl.general-data.id
    "general-public"  = aws_network_acl.general-public.id
    "protected"       = aws_network_acl.protected.id
  }[each.value.subnet_name]
  protocol    = each.value.protocol
  rule_action = each.value.rule_action
  rule_number = each.value.rule_number
  to_port     = each.value.to_port
}

resource "aws_network_acl_rule" "cica_custom_ap_db_rules" {
  for_each       = local.cica_db_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = strcontains(var.vpc_name, "production") ? aws_network_acl.general-data.id : aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "hmpps_custom_ssh_rules" {
  for_each       = local.hmpps_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "platforms_ssh_rules" {
  for_each       = local.platforms_ssh_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "sandbox_dms_oracle_rules" {
  for_each       = local.sandbox_dms_oracle_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}

resource "aws_network_acl_rule" "platform_dms_oracle_rules" {
  for_each       = local.platform_dms_oracle_rules_to_apply
  cidr_block     = each.value.cidr_block
  egress         = each.value.egress
  from_port      = each.value.from_port
  network_acl_id = aws_network_acl.general-private.id
  protocol       = each.value.protocol
  rule_action    = each.value.rule_action
  rule_number    = each.value.rule_number
  to_port        = each.value.to_port
}
