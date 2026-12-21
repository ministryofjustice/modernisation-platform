locals {
  laa_vpc_keys = [
    "laa-production",
    "laa-preproduction",
    "laa-test",
    "laa-development"
  ]

  # SSH NACL rules specific to LAA VPCs. Note that these apply to all four shared vpcs, not just development.
  laa_ssh_acl_rules = {
    laa_development_subnet_a_ssh = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6010
    }
    laa_development_subnet_b_ssh = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6011
    }
    laa_development_subnet_c_ssh = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6012
    }
  }

  # Determine if the current VPC is in the LAA set
  apply_laa_ssh_rules = contains(local.laa_vpc_keys, var.vpc_name)

  # Only expose SSH rules for LAA environments
  laa_ssh_rules_to_apply = local.apply_laa_ssh_rules ? local.laa_ssh_acl_rules : {}


  # LAA Custom Egress Ports

  laa_custom_egress_tcp_acl_rules = {
    laa_general_private_subnet_a_ftp_custom = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 8022
      to_port     = 8022
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6050
    }
    laa_general_private_subnet_b_ftp_custom = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 8022
      to_port     = 8022
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6051
    }
    laa_general_private_subnet_c_ftp_custom = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 8022
      to_port     = 8022
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 6052
    }
  }

  apply_laa_custom_tcp_rules = contains(local.laa_vpc_keys, var.vpc_name)

  laa_custom_tcp_rules_to_apply = local.apply_laa_custom_tcp_rules ? local.laa_custom_egress_tcp_acl_rules : {}


  # LAA ingress rules from Workspaces. Add/change these as required.
  # Note - only rule numbers between 2200 and 2219

  laa_workspaces_ingress_rule_list = [
    {
      laa_vpc_name    = "laa-development"
      rule_number     = 2200
      from_port       = 443
      to_port         = 443
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-test"
      rule_number     = 2200
      from_port       = 443
      to_port         = 443
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-preproduction"
      rule_number     = 2200
      from_port       = 443
      to_port         = 443
      workspaces_cidr = "10.27.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-production"
      rule_number     = 2200
      from_port       = 443
      to_port         = 443
      workspaces_cidr = "10.27.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-development"
      rule_number     = 2201
      from_port       = 9501
      to_port         = 9501
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-development"
      rule_number     = 2202
      from_port       = 9503
      to_port         = 9503
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    }
  ]

  # LAA egress rules for Workspaces traffic. These are typically stable ephemeral ranges.
  laa_workspaces_egress_rule_list = [
    {
      laa_vpc_name    = "laa-development"
      rule_number     = 2200
      from_port       = 1024
      to_port         = 65535
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-test"
      rule_number     = 2200
      from_port       = 1024
      to_port         = 65535
      workspaces_cidr = "10.26.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-preproduction"
      rule_number     = 2200
      from_port       = 1024
      to_port         = 65535
      workspaces_cidr = "10.27.130.0/23"
      subnet_name     = "general-private"
    },
    {
      laa_vpc_name    = "laa-production"
      rule_number     = 2200
      from_port       = 1024
      to_port         = 65535
      workspaces_cidr = "10.27.130.0/23"
      subnet_name     = "general-private"
    }
  ]

  laa_workspaces_ingress_rules_to_apply = {
    for idx, rule in local.laa_workspaces_ingress_rule_list :
    format("laa_workspaces_ingress_%s_%d_%d_%03d", rule.subnet_name, rule.from_port, rule.to_port, idx) => {
      cidr_block  = rule.workspaces_cidr
      egress      = false
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = rule.rule_number
      subnet_name = rule.subnet_name
    } if rule.laa_vpc_name == var.vpc_name
  }

  laa_workspaces_egress_rules_to_apply = {
    for idx, rule in local.laa_workspaces_egress_rule_list :
    format("laa_workspaces_egress_%s_%d_%d_%03d", rule.subnet_name, rule.from_port, rule.to_port, idx) => {
      cidr_block  = rule.workspaces_cidr
      egress      = true
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = rule.rule_number
      subnet_name = rule.subnet_name
    } if rule.laa_vpc_name == var.vpc_name
  }

  laa_workspaces_rules_to_apply = merge(local.laa_workspaces_ingress_rules_to_apply, local.laa_workspaces_egress_rules_to_apply)


  # Custom Rules for access to selected CICA subnets from AP

  cica_vpc_keys = {
    cica-development = {
      cidr_block = "10.26.128.0/23"
    }
    cica-production = {
      cidr_block = "10.27.128.0/23"
    }
  }

  cica_general_private_ap_access_rules_base = {
    cica_general_private_subnets_ap_db_ingress = {
      egress      = false
      from_port   = 1521
      to_port     = 1521
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2015
    }
    # Note - egress ports are ephemeral and so need to wider in scope than just 1521.
    cica_general_private_subnets_ap_db_egress = {
      egress      = true
      from_port   = 1024
      to_port     = 65535
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2015
    }
  }

  apply_cica_ap_rules = contains(keys(local.cica_vpc_keys), var.vpc_name)

  cica_db_rules_to_apply = local.apply_cica_ap_rules ? {
    for rule_key, rule in local.cica_general_private_ap_access_rules_base :
    rule_key => merge(
      rule,
      { cidr_block = local.cica_vpc_keys[var.vpc_name].cidr_block }
    )
  } : {}

  # Custom Egress Rules for HMPPS

  hmpps_vpc_keys = {
    hmpps-production-a = {
      cidr_block  = "165.72.0.0/16",
      rule_number = 5500
    }
    hmpps-production-b = {
      cidr_block  = "199.40.0.0/16",
      rule_number = 5501

    }
  }

  hmpps_general_access_rules_base = {
    hmpps_general_access_rules_egress = {
      egress      = true
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      rule_action = "allow"
    }
  }

  apply_hmpps_ap_rules = anytrue([for key in keys(local.hmpps_vpc_keys) : strcontains(key, var.vpc_name)])

  hmpps_rules_to_apply = merge([
    for vpc_key, vpc_data in local.hmpps_vpc_keys : strcontains(vpc_key, var.vpc_name) ? {
      for rule_key, rule in local.hmpps_general_access_rules_base :
      "${rule_key}_${vpc_key}" => merge(
        rule,
        {
          cidr_block  = vpc_data.cidr_block
          rule_number = vpc_data.rule_number
        }
      )
    } : {}
  ]...)

  # Custom Egress Rules for Platforms

  platforms_vpc_keys = [
    "platforms-production",
    "platforms-preproduction",
    "platforms-test",
    "platforms-development"
  ]

  platforms_ssh_acl_rules = {
    platforms_general_private_ssh_egress = {
      cidr_block  = "0.0.0.0/0"
      egress      = true
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 5500
    }
  }

  apply_platforms_ssh_rules = contains(local.platforms_vpc_keys, var.vpc_name)

  platforms_ssh_rules_to_apply = local.apply_platforms_ssh_rules ? local.platforms_ssh_acl_rules : {}

  # Custom NACL Rules for Sandbox DMS Oracle access 
  sandbox_dms_oracle_acl_rules = {
    sandbox_dms_oracle_ingress = {
      cidr_block  = "10.26.16.0/21"
      egress      = false
      from_port   = 1521
      to_port     = 1521
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2020
    }

    sandbox_dms_oracle_egress = {
      cidr_block  = "10.26.16.0/21"
      egress      = true
      from_port   = 1024
      to_port     = 65535
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2020
    }
  }

  apply_sandbox_dms_oracle_rules    = var.vpc_name == "hmpps-development"
  sandbox_dms_oracle_rules_to_apply = local.apply_sandbox_dms_oracle_rules ? local.sandbox_dms_oracle_acl_rules : {}

  # Custom NACL Rules for Platform Development DMS Oracle Access 
  platform_dms_oracle_acl_rules = {
    platform_dms_oracle_ingress = {
      cidr_block  = "10.26.24.0/21"
      egress      = false
      from_port   = 1024
      to_port     = 65535
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2020
    }

    platform_dms_oracle_egress = {
      cidr_block  = "10.26.24.0/21"
      egress      = true
      from_port   = 1521
      to_port     = 1521
      protocol    = "tcp"
      rule_action = "allow"
      rule_number = 2020
    }
  }
  apply_platform_dms_oracle_rules    = var.vpc_name == "platforms-development"
  platform_dms_oracle_rules_to_apply = local.apply_platform_dms_oracle_rules ? local.platform_dms_oracle_acl_rules : {}

}
