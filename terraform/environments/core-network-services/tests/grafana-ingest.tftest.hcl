# Mocked plans for the Grafana Cloud ingest endpoints. The fixtures below are
# test-only placeholders, not real Grafana service names or DNS names.
# Run with TF_WORKSPACE=core-network-services-production terraform test
#   -filter=tests/grafana-ingest.tftest.hcl
mock_provider "aws" {
  override_during = plan

  mock_data "aws_region" {
    defaults = { region = "eu-west-2" }
  }

  mock_data "aws_vpc_endpoint_service" {
    defaults = { availability_zones = ["eu-west-2a", "eu-west-2b"] }
  }

  mock_resource "aws_security_group" {
    defaults = { id = "sg-00000000000000001" }
  }

  mock_resource "aws_route53profiles_profile" {
    defaults = { id = "rp-00000000000000001" }
  }

  mock_resource "aws_route53_zone" {
    defaults = {
      zone_id = "ZMOCKINGEST"
      arn     = "arn:aws:route53:::hostedzone/ZMOCKINGEST"
    }
  }

  mock_resource "aws_vpc_endpoint" {
    defaults = {
      dns_entry = [{
        dns_name       = "vpce-mock.vpce-svc-mock.eu-west-2.vpce.amazonaws.com"
        hosted_zone_id = "ZMOCKVPCE"
      }]
    }
  }
}

mock_provider "aws" {
  alias = "modernisation-platform"
}

mock_provider "aws" {
  alias = "modernisation-secrets-read"
}

mock_provider "aws" {
  alias = "core-eu-west-1"
}

mock_provider "aws" {
  alias = "aws-us-east-1"
}

mock_provider "time" {}
mock_provider "random" {}
mock_provider "tls" {}

override_data {
  target = data.aws_secretsmanager_secret_version.environment_management
  values = {
    secret_string = <<-JSON
      {"account_ids": {
        "cloud-platform-development": "111111111111",
        "cloud-platform-preproduction": "111111111111",
        "cloud-platform-nonlive": "111111111111",
        "cloud-platform-live": "111111111111",
        "container-platform-cd-nonlive": "111111111111",
        "container-platform-cd-live": "111111111111",
        "container-platform-hmpps-nonlive": "111111111111",
        "container-platform-hmpps-live": "111111111111",
        "container-platform-laa-nonlive": "111111111111",
        "container-platform-laa-live": "111111111111",
        "container-platform-octo-nonlive": "111111111111",
        "container-platform-octo-live": "111111111111"
      }}
    JSON
  }
}

override_module {
  target = module.vpc_centralised_endpoints
  outputs = {
    vpc_id = "vpc-00000000000000001"
    private_subnet_ids_by_az = {
      eu-west-2a = "subnet-00000000000000001"
      eu-west-2b = "subnet-00000000000000002"
      eu-west-2c = "subnet-00000000000000003"
    }
    non_tgw_subnet_ids_map = {
      private = ["subnet-00000000000000001", "subnet-00000000000000002", "subnet-00000000000000003"]
    }
    network_acls = { private = { id = "acl-00000000000000001" } }
  }
}

# Two cells. cell-a serves two stacks and shares one service between traces and
# OTLP; cell-b repeats the logs service of cell-a and has its own metrics service.
run "deduplicated_endpoints_cover_every_exposed_az" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks = ["stack-dev", "stack-prod"]
        services = {
          metrics          = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000a01", private_dns = "test-metrics-a.eu-west-2.vpce.grafana.net" }
          logs             = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000b02", private_dns = "test-logs.eu-west-2.vpce.grafana.net" }
          traces           = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000c03", private_dns = "test-gateway.eu-west-2.vpce.grafana.net" }
          otlp             = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000c03", private_dns = "test-gateway.eu-west-2.vpce.grafana.net" }
          profiles         = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000d04", private_dns = "test-profiles.eu-west-2.vpce.grafana.net" }
          fleet-management = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000e05", private_dns = "test-fleet.eu-west-2.vpce.grafana.net" }
        }
      }
      cell-b = {
        stacks = ["stack-other"]
        services = {
          metrics = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000f06", private_dns = "test-metrics-b.eu-west-2.vpce.grafana.net" }
          logs    = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000b02", private_dns = "test-logs.eu-west-2.vpce.grafana.net" }
        }
      }
    }
  }

  plan_options {
    target = [
      aws_vpc_endpoint.grafana_ingest,
      aws_security_group_rule.grafana_ingest_ingress,
      aws_route53_record.grafana_ingest,
      aws_route53profiles_resource_association.grafana_ingest,
    ]
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000a01"]
    values = { availability_zones = ["eu-west-2a", "eu-west-2c"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000b02"]
    values = { availability_zones = ["eu-west-2a", "eu-west-2b", "eu-west-2c"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000c03"]
    values = { availability_zones = ["eu-west-2b"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000e05"]
    values = { availability_zones = ["eu-west-2c"] }
  }

  assert {
    condition = (
      toset(keys(aws_vpc_endpoint.grafana_ingest)) == toset([
        "vpce-svc-00000000000000a01", "vpce-svc-00000000000000b02", "vpce-svc-00000000000000c03",
        "vpce-svc-00000000000000d04", "vpce-svc-00000000000000e05", "vpce-svc-00000000000000f06",
      ]) &&
      local.grafana_ingest_services["vpce-svc-00000000000000c03"].signals == tolist(["otlp", "traces"]) &&
      local.grafana_ingest_services["vpce-svc-00000000000000b02"].cells == tolist(["cell-a", "cell-b"]) &&
      local.grafana_ingest_services["vpce-svc-00000000000000b02"].stacks == tolist(["stack-dev", "stack-other", "stack-prod"])
    )
    error_message = "Services shared by protocols, stacks or cells must produce one endpoint each, recording every signal, cell and stack."
  }

  assert {
    condition = (
      aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000a01"].subnet_ids == toset(["subnet-00000000000000001", "subnet-00000000000000003"]) &&
      aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000b02"].subnet_ids == toset(["subnet-00000000000000001", "subnet-00000000000000002", "subnet-00000000000000003"]) &&
      aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000c03"].subnet_ids == toset(["subnet-00000000000000002"]) &&
      aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000d04"].subnet_ids == toset(["subnet-00000000000000001", "subnet-00000000000000002"]) &&
      aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000e05"].subnet_ids == toset(["subnet-00000000000000003"])
    )
    error_message = "Each endpoint must use exactly the hub private subnets in the AZs its service exposes."
  }

  assert {
    condition = alltrue([for key, endpoint in aws_vpc_endpoint.grafana_ingest :
      endpoint.vpc_id == module.vpc_centralised_endpoints.vpc_id &&
      endpoint.vpc_endpoint_type == "Interface" &&
      endpoint.service_name == local.grafana_ingest_services[key].service_name &&
      endpoint.security_group_ids == toset([aws_security_group.grafana_ingest[key].id]) &&
      !endpoint.private_dns_enabled &&
      endpoint.tags["GrafanaServices"] == join(",", local.grafana_ingest_services[key].signals)
    ])
    error_message = "Ingest endpoints must be hub Interface endpoints with explicit PHZ DNS and their own security group."
  }

  assert {
    condition = alltrue([for key, rule in aws_security_group_rule.grafana_ingest_ingress :
      rule.type == "ingress" && rule.protocol == "tcp" &&
      rule.from_port == 443 && rule.to_port == 443 &&
      rule.security_group_id == aws_security_group.grafana_ingest[key].id &&
      toset(rule.cidr_blocks) == toset(flatten(values(local.grafana_pdc_consumer_cidrs))) &&
      length(rule.cidr_blocks) == 24
    ])
    error_message = "Primary and pod CIDRs of all twelve CP3 VPCs must reach each ingest endpoint on TCP 443 only."
  }

  assert {
    condition = alltrue([for key, service in local.grafana_ingest_services :
      aws_route53_zone.grafana_ingest[key].name == service.private_dns &&
      one(aws_route53_zone.grafana_ingest[key].vpc).vpc_id == module.vpc_centralised_endpoints.vpc_id &&
      aws_route53_record.grafana_ingest[key].name == service.private_dns &&
      aws_route53_record.grafana_ingest[key].type == "A" &&
      one(aws_route53_record.grafana_ingest[key].alias).name == aws_vpc_endpoint.grafana_ingest[key].dns_entry[0].dns_name &&
      one(aws_route53_record.grafana_ingest[key].alias).zone_id == aws_vpc_endpoint.grafana_ingest[key].dns_entry[0].hosted_zone_id &&
      aws_route53profiles_resource_association.grafana_ingest[key].profile_id == aws_route53profiles_profile.centralised_endpoint_dns_profile.id &&
      aws_route53profiles_resource_association.grafana_ingest[key].resource_arn == aws_route53_zone.grafana_ingest[key].arn &&
      length(aws_route53profiles_resource_association.grafana_ingest[key].name) <= 64
    ])
    error_message = "Each private name must alias its own endpoint and be shared through the existing Profile."
  }
}

run "partial_az_coverage_is_rejected" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks   = ["stack-dev"]
        services = { metrics = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000a01", private_dns = "test-metrics-a.eu-west-2.vpce.grafana.net" } }
      }
    }
  }

  plan_options {
    target = [aws_vpc_endpoint.grafana_ingest]
  }

  # The hub has subnets in a, b and c only, so d would be left uncovered.
  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000a01"]
    values = { availability_zones = ["eu-west-2a", "eu-west-2d"] }
  }

  expect_failures = [aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000a01"]]
}

run "service_without_azs_is_rejected" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks   = ["stack-dev"]
        services = { logs = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000b02", private_dns = "test-logs.eu-west-2.vpce.grafana.net" } }
      }
    }
  }

  plan_options {
    target = [aws_vpc_endpoint.grafana_ingest]
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-00000000000000b02"]
    values = { availability_zones = [] }
  }

  expect_failures = [aws_vpc_endpoint.grafana_ingest["vpce-svc-00000000000000b02"]]
}

run "public_grafana_name_is_rejected" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks   = ["stack-dev"]
        services = { metrics = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000a01", private_dns = "prometheus-prod-01-prod-gb-south-0.grafana.net" } }
      }
    }
  }

  plan_options {
    target = [aws_vpc_endpoint.grafana_ingest]
  }

  expect_failures = [var.grafana_ingest_cells]
}

run "service_with_two_private_names_is_rejected" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks = ["stack-dev"]
        services = {
          metrics = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000a01", private_dns = "test-metrics-a.eu-west-2.vpce.grafana.net" }
          otlp    = { service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-00000000000000a01", private_dns = "test-otlp.eu-west-2.vpce.grafana.net" }
        }
      }
    }
  }

  plan_options {
    target = [aws_vpc_endpoint.grafana_ingest]
  }

  expect_failures = [var.grafana_ingest_cells]
}

# Uses the reviewed default values, so a typo in them fails validation or this plan.
run "reviewed_default_services_create_one_endpoint_each" {
  command = plan

  plan_options {
    target = [
      aws_vpc_endpoint.grafana_ingest,
      aws_security_group_rule.grafana_ingest_ingress,
      aws_route53_record.grafana_ingest,
      aws_route53profiles_resource_association.grafana_ingest,
    ]
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-09c787111642a86a8"]
    values = { availability_zones = ["eu-west-2b", "eu-west-2c"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-03ae8f3469a0d6609"]
    values = { availability_zones = ["eu-west-2b", "eu-west-2c"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-04ca44bd97565e152"]
    values = { availability_zones = ["eu-west-2b", "eu-west-2c"] }
  }

  override_data {
    target = data.aws_vpc_endpoint_service.grafana_ingest["vpce-svc-08efb705675fda8d6"]
    values = { availability_zones = ["eu-west-2b", "eu-west-2c"] }
  }

  assert {
    condition = (
      toset(keys(aws_vpc_endpoint.grafana_ingest)) == toset([
        "vpce-svc-09c787111642a86a8", "vpce-svc-03ae8f3469a0d6609", "vpce-svc-04ca44bd97565e152",
        "vpce-svc-08efb705675fda8d6",
      ]) &&
      local.grafana_ingest_services["vpce-svc-09c787111642a86a8"].private_dns == "mimir-prod-55-cortex-gw.eu-west-2.vpce.grafana.net" &&
      local.grafana_ingest_services["vpce-svc-03ae8f3469a0d6609"].private_dns == "loki-prod-035-cortex-gw.eu-west-2.vpce.grafana.net" &&
      local.grafana_ingest_services["vpce-svc-04ca44bd97565e152"].private_dns == "tempo-prod-25-cortex-gw.eu-west-2.vpce.grafana.net" &&
      alltrue([for service in values(local.grafana_ingest_services) : service.stacks == tolist(["mojobservabilitydevelopment", "mojobservabilityproduction"])])
    )
    error_message = "The reviewed metrics, logs, traces and OTLP services must each get one endpoint shared by both stacks."
  }

  assert {
    condition = (
      aws_vpc_endpoint.grafana_ingest["vpce-svc-08efb705675fda8d6"].service_name == "com.amazonaws.vpce.eu-west-2.vpce-svc-08efb705675fda8d6" &&
      aws_vpc_endpoint.grafana_ingest["vpce-svc-08efb705675fda8d6"].subnet_ids == toset(["subnet-00000000000000002", "subnet-00000000000000003"]) &&
      !aws_vpc_endpoint.grafana_ingest["vpce-svc-08efb705675fda8d6"].private_dns_enabled &&
      aws_security_group_rule.grafana_ingest_ingress["vpce-svc-08efb705675fda8d6"].protocol == "tcp" &&
      aws_security_group_rule.grafana_ingest_ingress["vpce-svc-08efb705675fda8d6"].from_port == 443 &&
      aws_security_group_rule.grafana_ingest_ingress["vpce-svc-08efb705675fda8d6"].to_port == 443 &&
      toset(aws_security_group_rule.grafana_ingest_ingress["vpce-svc-08efb705675fda8d6"].cidr_blocks) == toset(flatten(values(local.grafana_pdc_consumer_cidrs))) &&
      aws_route53_zone.grafana_ingest["vpce-svc-08efb705675fda8d6"].name == "prod-gb-south-1-otlp-gateway.eu-west-2.vpce.grafana.net" &&
      aws_route53_record.grafana_ingest["vpce-svc-08efb705675fda8d6"].name == aws_route53_zone.grafana_ingest["vpce-svc-08efb705675fda8d6"].name &&
      one(aws_route53_record.grafana_ingest["vpce-svc-08efb705675fda8d6"].alias).name == aws_vpc_endpoint.grafana_ingest["vpce-svc-08efb705675fda8d6"].dns_entry[0].dns_name &&
      aws_route53profiles_resource_association.grafana_ingest["vpce-svc-08efb705675fda8d6"].resource_arn == aws_route53_zone.grafana_ingest["vpce-svc-08efb705675fda8d6"].arn &&
      aws_route53profiles_resource_association.grafana_ingest["vpce-svc-08efb705675fda8d6"].profile_id == aws_route53profiles_profile.centralised_endpoint_dns_profile.id
    )
    error_message = "The distinct OTLP gateway must cover both exposed AZs, admit CP3 on TCP 443 and share its private DNS through the Profile."
  }
}

run "malformed_service_name_is_rejected" {
  command = plan

  variables {
    grafana_ingest_cells = {
      cell-a = {
        stacks   = ["stack-dev"]
        services = { metrics = { service_name = "vpce-svc-00000000000000a01", private_dns = "test-metrics-a.eu-west-2.vpce.grafana.net" } }
      }
    }
  }

  plan_options {
    target = [aws_vpc_endpoint.grafana_ingest]
  }

  expect_failures = [var.grafana_ingest_cells]
}
