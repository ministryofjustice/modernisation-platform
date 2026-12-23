mock_provider "aws" {
  mock_data "aws_vpc" {
    defaults = {
      cidr_block = "10.0.0.0/16"
    }
  }

  mock_data "aws_subnets" {
    defaults = {
      ids = []
    }
  }
}

run "block_ips_on_public_nacl" {
  command = apply

  variables {
    tags_prefix = "test"
    vpc_name    = "test"
  }

  assert {
    condition = toset(keys(aws_network_acl_rule.public_subnet_blocked_ips)) == toset([
      "159.26.119.67/32",
      "18.168.1.44/32",
      "52.56.214.195/32",
      "13.42.111.82/32",
      "35.177.145.184/32",
      "13.230.30.133/32",
    ])
    error_message = "The public NACL must block all six specified IP addresses."
  }

  assert {
    condition = length(aws_network_acl_rule.public_subnet_blocked_ips) == 6 && alltrue([
      for rule in aws_network_acl_rule.public_subnet_blocked_ips :
      rule.network_acl_id == aws_network_acl.general-public.id &&
      rule.egress == false &&
      rule.rule_action == "deny" &&
      rule.protocol == "-1" &&
      rule.rule_number < 1000
    ])
    error_message = "All six IPs must be denied on the public NACL before existing allow rules."
  }

  assert {
    condition     = length(toset([for rule in aws_network_acl_rule.public_subnet_blocked_ips : rule.rule_number])) == 6
    error_message = "Each deny rule must have a unique rule number."
  }
}
