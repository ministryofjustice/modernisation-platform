package policies.networking

import rego.v1

expected :=
{
  "subnet_sets": {
    "garden-sandbox": {
      "general": {
        "cidr": "10.231.0.0/21",
        "accounts": [
          "sprinkler-development"
        ]
      }
    },
    "house-sandbox": {
      "general": {
        "cidr": "10.231.8.0/21",
        "accounts": [
          "cooker-development"
        ]
      }
    },
    "cica-development": {
      "general": {
        "cidr": "10.26.32.0/21",
        "accounts": [
          "cica-sandbox-development",
          "cica-tariff-development"
        ]
      }
    },
    "cica-test": {
      "general": {
        "cidr": "10.26.112.0/21",
        "accounts": [
          "cica-tariff-test"
        ]
      }
    },
    "cica-preproduction": {
      "general": {
        "cidr": "10.27.88.0/21",
        "accounts": [
        ]
      }
    },
    "cica-production": {
      "general": {
        "cidr": "10.27.80.0/21",
        "accounts": [
          "cica-tariff-production"
        ]
      }
    },
    "cjse-development": {
      "general": {
        "cidr": "10.26.80.0/21",
        "accounts": [
        ]
      }
    },
    "cjse-test": {
      "general": {
        "cidr": "10.26.88.0/21",
        "accounts": [
        ]
      }
    },
    "cjse-preproduction": {
      "general": {
        "cidr": "10.27.120.0/21",
        "accounts": [
        ]
      }
    },
    "cjse-production": {
      "general": {
        "cidr": "10.27.112.0/21",
        "accounts": [
        ]
      }
    },
    "hmcts-development": {
      "general": {
        "cidr": "10.26.40.0/21",
        "accounts": [
              "dacp-development",
              "hmcts-claude-provider-development",
              "ncas-development",
              "pra-registe-development",
              "tipstaff-development",
              "tribunals-development",
              "wardship-development",
              "xhibit-portal-development"
            ]
      }
    },
    "hmcts-test": {
      "general": {
        "cidr": "10.26.104.0/21",
        "accounts": [
        ]
      }
    },
    "hmcts-preproduction": {
      "general": {
        "cidr": "10.27.24.0/21",
        "accounts": [
          "xhibit-portal-preproduction",
          "tipstaff-preproduction",
          "tribunals-preproduction",
          "dacp-preproduction",
          "pra-register-preproduction",
          "ncas-preproduction",
          "wardship-preproduction"
        ]
      }
    },
    "hmcts-production": {
      "general": {
        "cidr": "10.27.16.0/21",
        "accounts": [
          "xhibit-portal-production",
          "tipstaff-production",
          "tribunals-production",
          "dacp-production",
          "pra-register-production",
          "ncas-production",
          "wardship-production"
        ]
      }
    },
    "hmpps-development": {
      "general": {
        "cidr": "10.26.24.0/21",
        "accounts": [
              "cfo-data-management-system-development",
              "delius-alfresco-development",
              "delius-core-development",
              "delius-iaps-development",
              "delius-jitbit-development",
              "delius-mis-development",
              "digital-prison-reporting-development",
              "electronic-monitoring-data-development",
              "equip-development",
              "eucs-appstream-development",
              "hmpps-court-data-ingestion-api-development",
              "hmpps-domain-services-development",
              "hmpps-esupervision-development",
              "hmpps-oem-development",
              "london-unpaid-work-development",
              "nomis-data-hub-development",
              "nomis-development",
              "oasys-development",
              "performance-hub-development",
              "ppud-development",
              "refer-monitor-development",
              "vcms-development"
            ]
      }
    },
    "hmpps-test": {
      "general": {
        "cidr": "10.26.8.0/21",
        "accounts": [
          "nomis-test",
          "oasys-test",
          "digital-prison-reporting-test",
          "delius-alfresco-test",
          "delius-jitbit-test",
          "nomis-combined-reporting-test",
          "nomis-data-hub-test",
          "hmpps-oem-test",
          "hmpps-domain-services-test",
          "delius-core-test",
          "oasys-national-reporting-test",
          "vcms-test"
        ]
      }
    },
    "hmpps-preproduction": {
      "general": {
        "cidr": "10.27.0.0/21",
        "accounts": [
          "cfo-data-management-system-preproduction",
          "corporate-staff-rostering-preproduction",
          "delius-alfresco-preproduction",
          "delius-core-preproduction",
          "delius-iaps-preproduction",
          "delius-jitbit-preproduction",
          "delius-mis-preproduction",
          "digital-prison-reporting-preproduction",
          "electronic-monitoring-data-preproduction",
          "hmpps-court-data-ingestion-api-preproduction",
          "hmpps-domain-services-preproduction",
          "hmpps-oem-preproduction",
          "nomis-preproduction",
          "nomis-combined-reporting-preproduction",
          "nomis-data-hub-preproduction",
          "oasys-preproduction",
          "oasys-national-reporting-preproduction",
          "performance-hub-preproduction",
          "planetfm-preproduction",
          "ppud-preproduction",
          "vcms-preproduction"
        ]
      }
    },
    "hmpps-production": {
      "general": {
        "cidr": "10.27.8.0/21",
        "accounts": [
              "cfo-data-management-system-production",
              "corporate-staff-rostering-production",
              "delius-alfresco-production",
              "delius-core-production",
              "delius-core-training-production",
              "delius-iaps-production",
              "delius-jitbit-production",
              "delius-mis-production",
              "digital-prison-reporting-production",
              "electronic-monitoring-data-production",
              "equip-production",
              "eucs-appstream-production",
              "hmpps-court-data-ingestion-api-production",
              "hmpps-domain-services-production",
              "hmpps-esupervision-production",
              "hmpps-oem-production",
              "london-unpaid-work-production",
              "nomis-combined-reporting-production",
              "nomis-data-hub-production",
              "nomis-production",
              "oasys-national-reporting-production",
              "oasys-production",
              "performance-hub-production",
              "planetfm-production",
              "ppud-production",
              "prison-retail-production",
              "vcms-production"
            ]
      }
    },
    "hq-development": {
      "general": {
        "cidr": "10.26.48.0/21",
        "accounts": [
          "cdpt-ifs-development",
          "splink-benchmarking-development"
        ]
      }
    },
    "hq-test": {
      "general": {
        "cidr": "10.26.120.0/21",
        "accounts": [
          "threat-and-vulnerability-mgmt-production"
        ]
      }
    },
    "hq-preproduction": {
      "general": {
        "cidr": "10.27.40.0/21",
        "accounts": [
          "cdpt-ifs-preproduction"
        ]
      }
    },
    "hq-production": {
      "general": {
        "cidr": "10.27.32.0/21",
        "accounts": [
          "cdpt-ifs-production"
        ]
      }
    },
    "laa-development": {
      "general": {
        "cidr": "10.26.56.0/21",
        "accounts": [
              "apex-development",
              "ccms-ebs-ai-development",
              "ccms-ebs-development",
              "ccms-ebs-upgrade-development",
              "ccms-edrms-development",
              "ccms-feasibility-development",
              "ccms-oia-development",
              "ccms-pui-development",
              "ccms-pui-internal-development",
              "ccms-upg-development",
              "contract-work-administration-development",
              "data-factory-laa-development",
              "edw-19c-development",
              "laa-ai-enablement-development",
              "laa-ccms-soa-development",
              "laa-cis-development",
              "laa-enterprise-service-bus-development",
              "laa-oem-development",
              "laa-pui-secure-browser-development",
              "maat-development",
              "maatdb-development",
              "mlra-development",
              "mojfin-development",
              "oas-development"
            ]
      }
    },
    "laa-test": {
      "general": {
        "cidr": "10.26.96.0/21",
        "accounts": [
              "apex-test",
              "ccms-ebs-test",
              "ccms-ebs-upgrade-test",
              "ccms-edrms-test",
              "ccms-oia-test",
              "ccms-pui-internal-test",
              "ccms-pui-test",
              "contract-work-administration-test",
              "data-factory-laa-test",
              "edw-19c-test",
              "laa-ccms-soa-test",
              "laa-enterprise-service-bus-test",
              "laa-oem-test",
              "laa-pui-secure-browser-test",
              "maat-test",
              "maatdb-test",
              "mlra-test",
              "mojfin-test",
              "oas-test"
            ]
      }
    },
    "laa-preproduction": {
      "general": {
        "cidr": "10.27.72.0/21",
        "accounts": [
              "apex-preproduction",
              "ccms-ebs-preproduction",
              "ccms-edrms-preproduction",
              "ccms-oia-preproduction",
              "ccms-pui-internal-preproduction",
              "ccms-pui-preproduction",
              "contract-work-administration-preproduction",
              "edw-19c-preproduction",
              "laa-ccms-soa-preproduction",
              "laa-cis-preproduction",
              "data-factory-laa-preproduction",
              "laa-oem-preproduction",
              "laa-pui-secure-browser-preproduction",
              "maat-preproduction",
              "maatdb-preproduction",
              "mlra-preproduction",
              "mojfin-preproduction",
              "oas-preproduction"
            ]
      }
    },
    "laa-production": {
      "general": {
        "cidr": "10.27.64.0/21",
        "accounts": [
              "apex-production",
              "ccms-ebs-production",
              "ccms-edrms-production",
              "ccms-oia-production",
              "ccms-pui-internal-production",
              "ccms-pui-production",
              "contract-work-administration-production",
              "edw-19c-production",
              "laa-ccms-soa-production",
              "laa-enterprise-service-bus-production",
              "laa-oem-production",
              "laa-pui-secure-browser-production",
              "maat-production",
              "maatdb-production",
              "mlra-production",
              "mojfin-production",
              "oas-production"
            ]
      }
    },
    "opg-development": {
      "general": {
        "cidr": "10.26.72.0/21",
        "accounts": [
        ]
      }
    },
    "opg-test": {
      "general": {
        "cidr": "10.26.64.0/21",
        "accounts": [
        ]
      }
    },
    "opg-preproduction": {
      "general": {
        "cidr": "10.27.56.0/21",
        "accounts": [
        ]
      }
    },
    "opg-production": {
      "general": {
        "cidr": "10.27.48.0/21",
        "accounts": [
        ]
      }
    },
    "platforms-development": {
      "general": {
        "cidr": "10.26.16.0/21",
        "accounts": [
          "analytical-platform-ingestion-development",
          "analytical-platform-next-poc-hub-deveopment",
          "analytical-platform-next-poc-producer-development",
          "coat-development",
          "data-factory-corporate-development",
          "data-factory-moj-development",
          "data-platform-development",
          "data-platform-factory-one-development",
          "data-platform-factory-two-development",
          "data-platform-governance-development",
          "developer-experience-development",
          "example-development",
          "integration-hub-api-development",
          "integration-hub-development",
          "integration-hub-events-development",
          "integration-hub-file-transfer-development",
          "observability-platform-development",
          "octo-development",
          "octo-engineering-ai-enablement-development",
          "panda-cyber-appsec-lab-development",
          "platform-operations-development"
        ]
      }
    },
    "platforms-test": {
      "general": {
        "cidr": "10.26.0.0/21",
        "accounts": [
          "data-factory-corporate-test",
          "data-factory-moj-test",
          "data-platform-test",
          "data-platform-governance-test",
          "developer-experience-test",
          "integration-hub-file-transfer-test",
          "integration-hub-test",
          "testing-test"
        ]
      }
    },
    "platforms-preproduction": {
      "general": {
        "cidr": "10.27.104.0/21",
        "accounts": [
          "data-factory-moj-preproduction",
          "data-platform-preproduction",
          "data-platform-governance-preproduction",
          "developer-experience-preproduction",
          "integration-hub-preproduction"
        ]
      }
    },
    "platforms-production": {
      "general": {
        "cidr": "10.27.96.0/21",
        "accounts": [
          "analytical-platform-common-production",
          "analytical-platform-ingestion-production",
          "coat-production",
          "data-platform-production",
          "data-platform-governance-production",
          "developer-experience-production",
          "integration-hub-file-transfer-production",
          "integration-hub-production",
          "long-term-storage-production",
          "observability-platform-production",
          "octo-engineering-ai-enablement-production",
          "platform-operations-production"
        ]
      }
    },
    "yjb-development": {
      "general": {
        "cidr": "10.26.144.0/21",
        "accounts": [
          "youth-justice-app-framework-development"
        ]
      }
    },
    "yjb-test": {
      "general": {
        "cidr": "10.26.152.0/21",
        "accounts": [
          "youth-justice-app-framework-test"
        ]
      }
    },
    "yjb-preproduction": {
      "general": {
        "cidr": "10.27.144.0/21",
        "accounts": [
        ]
      }
    },
    "yjb-production": {
      "general": {
        "cidr": "10.27.152.0/21",
        "accounts": [
        ]
      }
    },
    "justice-ai-unit-development": {
      "general": {
        "cidr": "10.26.160.0/21",
        "accounts": [
        ]
      }
    },
    "justice-ai-unit-test": {
      "general": {
        "cidr": "10.26.168.0/21",
        "accounts": [
        ]
      }
    },
    "justice-ai-unit-preproduction": {
      "general": {
        "cidr": "10.27.160.0/21",
        "accounts": [
        ]
      }
    },
    "justice-ai-unit-production": {
      "general": {
        "cidr": "10.27.176.0/21",
        "accounts": [
        ]
      }
    }
  }
}
