# Grafana Cloud ingest (metrics, logs, traces, OTLP, profiles, Fleet Management)
# PrivateLink endpoints for the centralised endpoints hub. They follow the
# pattern in vpc-endpoints-grafana-pdc.tf: one hub endpoint per distinct Grafana
# service, explicit private hosted zones and a share through the existing
# centralised-endpoints Route 53 Profile, so CP3 VPCs resolve the private names.
#
# Only services listed in var.grafana_ingest_cells get an endpoint. Collectors
# (Grafana Alloy) must be configured separately to send to the private DNS
# names; this file moves no telemetry.

variable "grafana_ingest_cells" {
  description = <<-EOT
    Grafana Cloud PrivateLink ingest services, grouped by a reviewed label and
    reviewed by hand. Service names and private DNS names belong to the Grafana
    cell/backend cluster, not the stack, so list every stack that uses the
    values in `stacks`. Signals in one group may sit on different backend
    clusters. Endpoints and zones are de-duplicated by service name, so entries
    that point at the same service (across groups, stacks or ingest protocols)
    create only one endpoint.

    Copy the values from the grafana.com portal (Stack > service Details >
    "Send ... using AWS PrivateLink") or from the grafana_cloud_stack
    attributes <service>_private_connectivity_info_service_name and
    _private_dns. Never guess them. Supported service keys are metrics, logs,
    traces, otlp, profiles, fleet-management and graphite.

    Example (illustrative placeholders, not real values):
      "<cell-name>" = {
        stacks = ["mojobservabilitydevelopment", "mojobservabilityproduction"]
        services = {
          metrics = {
            service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-<id>"
            private_dns  = "<cell-name>.eu-west-2.vpce.grafana.net"
          }
        }
      }
  EOT

  type = map(object({
    stacks = list(string)
    services = map(object({
      service_name = string
      private_dns  = string
    }))
  }))

  # Reviewed values from the Grafana portal. Entries are labels for reviewed
  # groups: a group may span services on different backend clusters, and
  # endpoints are de-duplicated by service name across groups.
  #
  # Both stacks (mojobservabilitydevelopment 1907843 and
  # mojobservabilityproduction 1907875) use the same metrics, logs, traces and OTLP
  # services. A stack with different values needs its own group.
  # Profiles, Fleet Management and Graphite have no reviewed values yet.
  default = {
    prod-gb-south-1 = {
      stacks = ["mojobservabilitydevelopment", "mojobservabilityproduction"]
      services = {
        # Grafana cluster prod-gb-south-1, backend mimir-prod-55; AZ IDs euw2-az2, euw2-az3.
        metrics = {
          service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-09c787111642a86a8"
          private_dns  = "mimir-prod-55-cortex-gw.eu-west-2.vpce.grafana.net"
        }
        # Backend loki-prod-035; AZ IDs euw2-az2, euw2-az3.
        logs = {
          service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-03ae8f3469a0d6609"
          private_dns  = "loki-prod-035-cortex-gw.eu-west-2.vpce.grafana.net"
        }
        # Backend tempo-prod-25; AZ IDs euw2-az2, euw2-az3.
        traces = {
          service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-04ca44bd97565e152"
          private_dns  = "tempo-prod-25-cortex-gw.eu-west-2.vpce.grafana.net"
        }
        # OTLP/HTTP only over HTTPS on TCP 443; AZ IDs euw2-az2, euw2-az3.
        otlp = {
          service_name = "com.amazonaws.vpce.eu-west-2.vpce-svc-08efb705675fda8d6"
          private_dns  = "prod-gb-south-1-otlp-gateway.eu-west-2.vpce.grafana.net"
        }
      }
    }
  }

  validation {
    condition = alltrue([
      for name, cell in var.grafana_ingest_cells :
      can(regex("^[a-z0-9][a-z0-9-]*$", name)) && length(cell.stacks) > 0 && length(cell.services) > 0
    ])
    error_message = "Each Grafana ingest cell needs a lowercase name, at least one stack and at least one service."
  }

  validation {
    condition = alltrue(flatten([
      for cell in values(var.grafana_ingest_cells) : [
        for signal in keys(cell.services) :
        contains(["metrics", "logs", "traces", "otlp", "profiles", "fleet-management", "graphite"], signal)
      ]
    ]))
    error_message = "Grafana ingest service keys must be one of metrics, logs, traces, otlp, profiles, fleet-management or graphite."
  }

  validation {
    condition = alltrue(flatten([
      for cell in values(var.grafana_ingest_cells) : [
        for service in values(cell.services) :
        can(regex("^com\\.amazonaws\\.vpce\\.eu-west-2\\.vpce-svc-[0-9a-f]{8,17}$", service.service_name))
      ]
    ]))
    error_message = "Each Grafana ingest service_name must look like com.amazonaws.vpce.eu-west-2.vpce-svc-<id>, as listed on the Grafana portal."
  }

  # Restricting zones to *.eu-west-2.vpce.grafana.net stops a pasted public
  # Grafana name from overriding public DNS for every consumer VPC.
  validation {
    condition = alltrue(flatten([
      for cell in values(var.grafana_ingest_cells) : [
        for service in values(cell.services) :
        can(regex("^[a-z0-9]([a-z0-9-]*[a-z0-9])?\\.eu-west-2\\.vpce\\.grafana\\.net$", service.private_dns))
      ]
    ]))
    error_message = "Each Grafana ingest private_dns must look like <cell>.eu-west-2.vpce.grafana.net, as listed on the Grafana portal."
  }

  # A service has exactly one private DNS name, and a name belongs to one service.
  validation {
    condition = (
      length(distinct(flatten([for cell in values(var.grafana_ingest_cells) : [for service in values(cell.services) : service.service_name]]))) ==
      length(distinct(flatten([for cell in values(var.grafana_ingest_cells) : [for service in values(cell.services) : "${service.service_name} ${service.private_dns}"]]))) &&
      length(distinct(flatten([for cell in values(var.grafana_ingest_cells) : [for service in values(cell.services) : service.private_dns]]))) ==
      length(distinct(flatten([for cell in values(var.grafana_ingest_cells) : [for service in values(cell.services) : "${service.service_name} ${service.private_dns}"]])))
    )
    error_message = "Each Grafana ingest service_name must map to exactly one private_dns, and each private_dns to exactly one service_name."
  }
}

locals {
  # Every Grafana Cloud ingest service listens on TLS 443.
  grafana_ingest_port = 443

  grafana_ingest_entries = flatten([
    for cell, config in var.grafana_ingest_cells : [
      for signal, service in config.services : {
        cell         = cell
        stacks       = config.stacks
        signal       = signal
        service_name = service.service_name
        private_dns  = service.private_dns
        service_id   = regex("vpce-svc-[0-9a-f]+$", service.service_name)
      }
    ]
  ])

  # Keyed by endpoint service ID so protocols, stacks and cells that share a
  # service share one endpoint, security group, zone and Profile association.
  grafana_ingest_services = {
    for service_id, entries in { for entry in local.grafana_ingest_entries : entry.service_id => entry... } :
    service_id => {
      service_name = entries[0].service_name
      private_dns  = entries[0].private_dns
      signals      = sort(distinct([for entry in entries : entry.signal]))
      cells        = sort(distinct([for entry in entries : entry.cell]))
      stacks       = sort(distinct(flatten([for entry in entries : entry.stacks])))
    }
  }

  grafana_ingest_hub_azs = keys(module.vpc_centralised_endpoints.private_subnet_ids_by_az)

  # Grafana requires a subnet in every AZ the service exposes. AZ names come
  # from the hub account's provider, where the hub private subnets live.
  grafana_ingest_missing_azs = {
    for key, service in local.grafana_ingest_services : key => sort([
      for az in data.aws_vpc_endpoint_service.grafana_ingest[key].availability_zones : az
      if !contains(local.grafana_ingest_hub_azs, az)
    ])
  }

  grafana_ingest_subnet_ids = {
    for key, service in local.grafana_ingest_services : key => [
      for az, subnet_id in module.vpc_centralised_endpoints.private_subnet_ids_by_az : subnet_id
      if contains(data.aws_vpc_endpoint_service.grafana_ingest[key].availability_zones, az)
    ]
  }
}

data "aws_vpc_endpoint_service" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  service_name = each.value.service_name
}

resource "aws_security_group" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  name        = "${local.application_name}-grafana-ingest-${each.key}"
  description = "Grafana Cloud ingest endpoint ${each.key} access from CP3 VPCs"
  vpc_id      = module.vpc_centralised_endpoints.vpc_id

  tags = merge(local.tags, {
    Name            = "${local.application_name}-grafana-ingest-${join("-", each.value.signals)}"
    GrafanaServices = join(",", each.value.signals)
  })
}

resource "aws_security_group_rule" "grafana_ingest_ingress" {
  for_each = local.grafana_ingest_services

  description = "Allow CP3 VPC and pod traffic to the Grafana Cloud ingest endpoint"
  type        = "ingress"
  from_port   = local.grafana_ingest_port
  to_port     = local.grafana_ingest_port
  protocol    = "tcp"
  # The CP3 consumer set is shared with PDC so both stay aligned.
  cidr_blocks       = flatten(values(local.grafana_pdc_consumer_cidrs))
  security_group_id = aws_security_group.grafana_ingest[each.key].id

  lifecycle {
    precondition {
      condition     = toset(keys(local.grafana_pdc_consumer_cidrs)) == toset(keys(local.centralised_endpoint_consumer_accounts))
      error_message = "Grafana ingest CIDRs must cover exactly the CP3 accounts sharing the centralised endpoint Profile, including live."
    }

    # Pod CIDRs are admitted by the private NACL rules in vpc-endpoints-grafana-pdc.tf
    # (inbound TCP 443 and the ephemeral return path); ingest adds no NACL rules.
    precondition {
      condition = alltrue([
        for cidr in local.grafana_pdc_pod_cidr_ranges : anytrue([
          for rule in values(local.grafana_pdc_pod_ingress_rules) : rule.cidr == cidr && rule.port == local.grafana_ingest_port
        ])
      ])
      error_message = "Grafana ingest relies on the PDC pod CIDR NACL rules for TCP 443; keep them or add dedicated rules before removing them."
    }
  }
}

resource "aws_vpc_endpoint" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  vpc_id             = module.vpc_centralised_endpoints.vpc_id
  service_name       = each.value.service_name
  vpc_endpoint_type  = "Interface"
  subnet_ids         = local.grafana_ingest_subnet_ids[each.key]
  security_group_ids = [aws_security_group.grafana_ingest[each.key].id]

  # The explicit PHZs below serve both the hub and its shared Profile consumers.
  private_dns_enabled = false

  lifecycle {
    precondition {
      condition     = length(data.aws_vpc_endpoint_service.grafana_ingest[each.key].availability_zones) > 0
      error_message = "Grafana ingest service ${each.key} reports no supported AZs; check its service name."
    }

    precondition {
      condition     = length(local.grafana_ingest_missing_azs[each.key]) == 0
      error_message = "Grafana ingest service ${each.key} needs a hub private subnet in every AZ it exposes, but none exists in: ${join(", ", local.grafana_ingest_missing_azs[each.key])}."
    }
  }

  tags = merge(local.tags, {
    Name            = "${local.application_name}-grafana-ingest-${join("-", each.value.signals)}"
    GrafanaServices = join(",", each.value.signals)
  })
}

resource "aws_route53_zone" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  name = each.value.private_dns

  vpc {
    vpc_id = module.vpc_centralised_endpoints.vpc_id
  }

  tags = merge(local.tags, {
    Name            = "${local.application_name}-grafana-ingest-${join("-", each.value.signals)}"
    GrafanaServices = join(",", each.value.signals)
  })
}

resource "aws_route53_record" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  zone_id = aws_route53_zone.grafana_ingest[each.key].zone_id
  name    = each.value.private_dns
  type    = "A"

  alias {
    name                   = aws_vpc_endpoint.grafana_ingest[each.key].dns_entry[0].dns_name
    zone_id                = aws_vpc_endpoint.grafana_ingest[each.key].dns_entry[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53profiles_resource_association" "grafana_ingest" {
  for_each = local.grafana_ingest_services

  name         = "${local.application_name}-grafana-ingest-${each.key}"
  profile_id   = aws_route53profiles_profile.centralised_endpoint_dns_profile.id
  resource_arn = aws_route53_zone.grafana_ingest[each.key].arn

  depends_on = [aws_route53_record.grafana_ingest]
}
