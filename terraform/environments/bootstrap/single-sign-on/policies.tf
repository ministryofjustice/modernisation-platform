# IAM policies used for SSO and collaborator roles

# common policy and statements
resource "aws_iam_policy" "common_policy" {
  provider = aws.workspace
  name     = "common_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.common_statements.json
}

data "aws_iam_policy_document" "common_statements" {
  statement {
    sid    = "denyPermissions"
    effect = "Deny"
    actions = [
      "ec2:CreateVpc",
      "ec2:CreateSubnet",
      "ec2:CreateVpcPeeringConnection",
      "iam:AddClientIDToOpenIDConnectProvider",
      "iam:AddUserToGroup",
      "iam:AttachGroupPolicy",
      "iam:AttachUserPolicy",
      "iam:CreateAccountAlias",
      "iam:CreateGroup",
      "iam:CreateLoginProfile",
      "iam:CreateOpenIDConnectProvider",
      "iam:CreateSAMLProvider",
      "iam:CreateUser",
      "iam:CreateVirtualMFADevice",
      "iam:DeactivateMFADevice",
      "iam:DeleteAccountAlias",
      "iam:DeleteAccountPasswordPolicy",
      "iam:DeleteGroup",
      "iam:DeleteGroupPolicy",
      "iam:DeleteLoginProfile",
      "iam:DeleteOpenIDConnectProvider",
      "iam:DeleteSAMLProvider",
      "iam:DeleteUser",
      "iam:DeleteUserPermissionsBoundary",
      "iam:DeleteUserPolicy",
      "iam:DeleteVirtualMFADevice",
      "iam:DetachGroupPolicy",
      "iam:DetachUserPolicy",
      "iam:EnableMFADevice",
      "iam:RemoveClientIDFromOpenIDConnectProvider",
      "iam:RemoveUserFromGroup",
      "iam:ResyncMFADevice",
      "iam:UpdateAccountPasswordPolicy",
      "iam:UpdateGroup",
      "iam:UpdateLoginProfile",
      "iam:UpdateOpenIDConnectProviderThumbprint",
      "iam:UpdateSAMLProvider",
      "iam:UpdateUser"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "denyOnCicdMemberUser"
    effect = "Deny"
    actions = [
      "iam:AttachRolePolicy",
      "iam:DeleteRole",
      "iam:DeleteRolePermissionsBoundary",
      "iam:DeleteRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PutRolePermissionsBoundary",
      "iam:PutRolePolicy",
      "iam:UpdateAssumeRolePolicy",
      "iam:UpdateRole",
      "iam:UpdateRoleDescription"
    ]
    resources = ["arn:aws:iam::*:user/cicd-member-user"]
  }

  statement {
    sid = "assumeRolesInSharedAccounts"
    actions = [
      "sts:AssumeRole"
    ]
    resources = [
      "arn:aws:iam::*:role/ModernisationPlatformSSOReadOnly",
      "arn:aws:iam::*:role/read-log-records",
      "arn:aws:iam::*:role/member-delegation-read-only",
      "arn:aws:iam::${local.environment_management.account_ids["core-shared-services-production"]}:role/member-shared-services",
      "arn:aws:iam::${local.environment_management.account_ids["core-shared-services-production"]}:role/ad-fixngo-ec2-access",
      "arn:aws:iam::${data.aws_ssm_parameter.modernisation_platform_account_id.value}:role/modernisation-account-limited-read-member-access"
    ]
  }
}

# bedrock console policy -- to be retired when terraform support is introduced
# bedrock policy - member SSO and collaborators
resource "aws_iam_policy" "bedrock_policy" {
  provider = aws.workspace
  name     = "bedrock_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.bedrock_console.json
}

# source: https://docs.aws.amazon.com/bedrock/latest/userguide/security_iam_id-based-policy-examples.html#security_iam_id-based-policy-examples-console
data "aws_iam_policy_document" "bedrock_console" {
  #checkov:skip=CKV_AWS_111: This is a service policy
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "BedrockConsole"
    effect = "Allow"

    actions = [
      "bedrock:ListFoundationModels",
      "bedrock:GetFoundationModel",
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
      "bedrock:CreateModelCustomizationJob",
      "bedrock:GetModelCustomizationJob",
      "bedrock:GetFoundationModelAvailability",
      "bedrock:ListModelCustomizationJobs",
      "bedrock:StopModelCustomizationJob",
      "bedrock:GetCustomModel",
      "bedrock:ListCustomModels",
      "bedrock:DeleteCustomModel",
      "bedrock:CreateProvisionedModelThroughput",
      "bedrock:UpdateProvisionedModelThroughput",
      "bedrock:GetProvisionedModelThroughput",
      "bedrock:DeleteProvisionedModelThroughput",
      "bedrock:ListProvisionedModelThroughputs",
      "bedrock:ListTagsForResource",
      "bedrock:UntagResource",
      "bedrock:TagResource",
      "bedrock:CreateAgent",
      "bedrock:UpdateAgent",
      "bedrock:GetAgent",
      "bedrock:ListAgents",
      "bedrock:CreateActionGroup",
      "bedrock:UpdateActionGroup",
      "bedrock:GetActionGroup",
      "bedrock:ListActionGroups",
      "bedrock:CreateAgentDraftSnapshot",
      "bedrock:GetAgentVersion",
      "bedrock:ListAgentVersions",
      "bedrock:CreateAgentAlias",
      "bedrock:UpdateAgentAlias",
      "bedrock:GetAgentAlias",
      "bedrock:ListAgentAliases",
      "bedrock:InvokeAgent",
      "bedrock:PutFoundationModelEntitlement",
      "bedrock:GetModelInvocationLoggingConfiguration",
      "bedrock:PutModelInvocationLoggingConfiguration",
      "bedrock:CreateFoundationModelAgreement",
      "bedrock:DeleteFoundationModelAgreement",
      "bedrock:ListFoundationModelAgreementOffers",
      "bedrock:GetUseCaseForModelAccess",
      "bedrock:PutUseCaseForModelAccess"
    ]

    resources = ["*"]
  }
}

# developer policy - member SSO and collaborators
resource "aws_iam_policy" "developer" {
  provider = aws.workspace
  name     = "developer_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.developer_additional.json
}

# secrets manager editor policy - member SSO and collaborators
resource "aws_iam_policy" "secrets_manager_editor" {
  provider = aws.workspace
  name     = "secrets_manager_editor_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.secrets_manager_editor_additional.json
}

data "aws_iam_policy_document" "secrets_manager_editor_additional" {
  #checkov:skip=CKV_AWS_108: Required to read member-environment secrets
  #checkov:skip=CKV_AWS_111: Required to allow secrets updates across member-environment secrets
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "secretsManagerEditorAllow"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "secretsmanager:GetSecretValue",
      "secretsmanager:PutSecretValue",
      "secretsmanager:UpdateSecret",
      "secretsmanager:RestoreSecret"
    ]
    resources = ["*"]
  }
}

data "aws_iam_policy_document" "developer_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "developerAllow"
    effect = "Allow"
    actions = [
      "acm:ImportCertificate",
      "acm:AddTagsToCertificate",
      "acm:ExportCertificate",
      "acm:RemoveTagsFromCertificate",
      "application-autoscaling:ListTagsForResource",
      "arc-zonal-shift:CancelZonalShift",
      "arc-zonal-shift:GetManagedResource",
      "arc-zonal-shift:ListManagedResources",
      "arc-zonal-shift:ListZonalShifts",
      "arc-zonal-shift:StartZonalShift",
      "arc-zonal-shift:UpdateZonalShift",
      "autoscaling:StartInstanceRefresh",
      "autoscaling:UpdateAutoScalingGroup",
      "autoscaling:SetDesiredCapacity",
      "athena:Get*",
      "athena:List*",
      "athena:St*",
      "aws-marketplace:ViewSubscriptions",
      "backup:StartBackupJob",
      "cloudshell:CreateSession",
      "cloudshell:CreateEnvironment",
      "cloudshell:GetEnvironmentStatus",
      "cloudshell:StartEnvironment",
      "cloudshell:PutCredentials",
      "cloudshell:DescribeEnvironments",
      "cloudwatch:DisableAlarmActions",
      "cloudwatch:EnableAlarmActions",
      "cloudwatch:PutDashboard",
      "cloudwatch:PutMetricAlarm",
      "cloudwatch:List*",
      "cloudwatch:DeleteDashboards",
      "codebuild:ImportSourceCredentials",
      "codebuild:PersistOAuthToken",
      "compute-optimizer:*",
      "cur:DescribeReportDefinitions",
      "datasync:DescribeTask",
      "datasync:ListTasks",
      "datasync:StartTaskExecution",
      "datasync:TagResource",
      "ds:AccessDSData",
      "ds:*Tags*",
      "ds:*Snapshot*",
      "ds:ResetUserPassword",
      "ds-data:Describe*",
      "ds-data:List*",
      "ds-data:Search*",
      "ec2:AttachVolume",
      "ec2:St*",
      "ec2:RebootInstances",
      "ec2:Modify*",
      "ec2:CopyImage",
      "ec2:CreateImage",
      "ec2:CreateImageUsageReport",
      "ec2:CreateVolume",
      "ec2:CopyVolumes",
      "ec2:CopySnapshot",
      "ec2:CreateSnapshot*",
      "ec2:CreateTags",
      "ec2:DeleteSnapshot",
      "ec2:DescribeInstances",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeSnapshots",
      "ec2:DescribeVolumes",
      "ec2:DetachVolume",
      "ec2:ImportImage",
      "ec2:ImportSnapshot",
      "ec2:RegisterImage",
      "ec2:*SerialConsole*",
      "ec2:ModifyInstanceAttribute",
      "ec2-instance-connect:SendSerialConsoleSSHPublicKey",
      "ecr:BatchDeleteImage",
      "ecs:StartTask",
      "ecs:StopTask",
      "ecs:ListTagsForResource",
      "ecs:ListServices",
      "ecs:DescribeServices",
      "ecs:UpdateService",
      "ecs:ExecuteCommand",
      "eks:AccessKubernetesApi",
      "eks:Describe*",
      "eks:List*",
      "elasticloadbalancing:modifyListener",
      "elasticloadbalancing:AddListenerCertificates",
      "events:DisableRule",
      "events:EnableRule",
      "fis:*",
      "glue:GetConnection",
      "glue:GetConnections",
      "guardduty:*",
      "iam:CreateServiceLinkedRole",
      "identitystore:DescribeUser",
      "kinesisanalytics:List*",
      "kinesisanalytics:Describe*",
      "kinesisanalytics:DiscoverInputSchema",
      "kms:Decrypt*",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "kms:CreateGrant",
      "lambda:InvokeFunction",
      "lambda:UpdateFunctionCode",
      "logs:DeleteQueryDefinition",
      "logs:DescribeQueryDefinitions",
      "logs:StartQuery",
      "logs:PutQueryDefinition",
      "mq:Describe*",
      "mq:List*",
      "oam:ListTagsForResource",
      "rds:AddTagsToResource",
      "rds:CopyDB*",
      "rds:Create*",
      "rds:ModifyDBSnapshotAttribute",
      "rds:RestoreDBInstanceToPointInTime",
      "rds:RebootDB*",
      "rhelkb:GetRhelURL",
      "s3:ListBucket",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:DeleteObjectVersion",
      "s3:GetObjectAcl",
      "s3:PutObjectAcl",
      "s3:RestoreObject",
      "s3:*StorageLens*",
      "sagemaker:Describe*",
      "sagemaker:List*",
      "sagemaker:Query*",
      "secretsmanager:Get*",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecretVersionIds",
      "secretsmanager:PutSecretValue",
      "secretsmanager:UpdateSecret",
      "secretsmanager:RestoreSecret",
      "secretsmanager:RotateSecret",
      "securityhub:BatchUpdateFindings",
      "servicequotas:*",
      "ses:DeleteSuppressedDestination",
      "ses:PutAccountDetails",
      "ssm:*",
      "ssm-guiconnect:*",
      "sso:ListDirectoryAssociations",
      "support:*",
      "support-console:*",
      "states:*Execution",
      "states:Describe*",
      "states:List*",
      "states:Stop*",
      "states:Start*",
      "states:Test*",
      "wellarchitected:Get*",
      "wellarchitected:List*",
      "wellarchitected:ExportLens",
      "workspaces-web:ListSessions"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "snsAllow"
    effect = "Allow"
    actions = [
      "sns:Publish"
    ]
    resources = ["arn:aws:sns:*:*:Automation*"]
  }

  statement {
    sid    = "lambdaAllow"
    effect = "Allow"
    actions = [
      "lambda:InvokeFunction"
    ]
    resources = ["arn:aws:lambda:*:*:function:Automation*"]
  }

  statement {
    sid    = "iamOnCicdMemberAllow"
    effect = "Allow"
    actions = [
      "iam:CreateAccessKey",
      "iam:DeleteAccessKey",
      "iam:GetAccessKeyLastUsed",
      "iam:GetUser",
      "iam:ListAccessKeys",
      "iam:UpdateAccessKey"
    ]
    resources = ["arn:aws:iam::*:user/cicd-member-user"]
  }

  statement {
    sid       = "iamForECSAllow"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["ecs.amazonaws.com"]
    }
  }

  statement {
    sid    = "cloudWatchCrossAccountAllow"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole"
    ]
    resources = ["arn:aws:iam::*:role/aws-service-role/cloudwatch-crossaccount.amazonaws.com/AWSServiceRoleForCloudWatchCrossAccount"]
  }

  statement {
    sid    = "coreSharedServicesCreateGrantAllow"
    effect = "Allow"
    actions = [
      "kms:CreateGrant"
    ]
    resources = ["arn:aws:kms:*:${local.environment_management.account_ids["core-shared-services-production"]}:key/*"]
    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }

  # Additional statement that allows for the creation of on-demand AWS Backups.
  statement {
    sid       = "AllowPassRoleForBackup"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = ["arn:aws:iam::${local.environment_management.account_ids[terraform.workspace]}:role/AWSBackup"]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["backup.amazonaws.com"]
    }
  }

  # The following two statements add support for the AWS Transform CLI (CTX). These are the minimum set of permissions needed to use the product.
  statement {
    #checkov:skip=CKV_AWS_356: Needs to access multiple resources
    sid    = "AtxCliMinimum"
    effect = "Allow"
    actions = [
      "transform-custom:CompleteTransformationPackageUpload",
      "transform-custom:ConverseStream",
      "transform-custom:CreateTransformationPackageUrl",
      "transform-custom:ExecuteTransformation",
      "transform-custom:GetCampaign",
      "transform-custom:UpdateCampaignRepositoryStatus",
      "transform-custom:UpdateCampaign",
      "transform-custom:ListTransformationPackageMetadata",
      "transform-custom:GetTransformationPackageUrl",
    ]
    resources = ["*"]
  }
  statement {
    sid    = "AllowCreateServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole",
    ]
    resources = [
      "arn:aws:iam::${local.environment_management.account_ids[terraform.workspace]}:role/aws-service-role/transform-custom.amazonaws.com/AWSServiceRoleForAWSTransformCustom",
    ]
    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values   = ["transform-custom.amazonaws.com"]
    }
  }

}

# data engineering policy (developer + glue + some athena)
resource "aws_iam_policy" "data_engineering" {
  provider = aws.workspace
  name     = "data_engineering_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.data_engineering_additional.json
}

data "aws_iam_policy_document" "data_engineering_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "DataEngineeringAllow"
    effect = "Allow"
    actions = [
      "airflow:ListEnvironments",
      "airflow:GetEnvironment",
      "airflow:ListTagsForResource",
      "athena:DeleteNamedQuery",
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "apigateway:POST",
      "batch:*",
      "bedrock:PutUseCaseForModelAccess",
      "ce:CreateReport",
      "dms:StartReplicationTask",
      "dms:StopReplicationTask",
      "dms:ModifyReplicationTask",
      "dynamodb:DescribeTable",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
      "ecs:*Task",
      "glue:Batch*Partition",
      "glue:BatchDeleteTable",
      "glue:CreateDatabase",
      "glue:CreatePartition",
      "glue:StartCrawler",
      "glue:CreateSession",
      "glue:CreateTable",
      "glue:DeleteDatabase",
      "glue:DeletePartition",
      "glue:DeleteTable",
      "glue:Describe*",
      "glue:*JobRun",
      "glue:RunStatement",
      "glue:UpdateDatabase",
      "glue:UpdatePartition",
      "glue:UpdateTable",
      "glue:*DefinedFunction",
      "glue:*Job",
      "glue:Get*",
      "glue:List*",
      "glue:BatchGetJobs",
      "glue:*Trigger",
      "glue:TagResource",
      "glue:UntagResource",
      "lakeformation:GetDataLakeSettings",
      "lakeformation:PutDataLakeSettings",
      "lakeformation:GrantPermissions",
      "lakeformation:BatchGrantPermissions",
      "lakeformation:RevokePermissions",
      "lakeformation:BatchRevokePermissions",
      "lakeformation:ListLakeFormationOptIns",
      "lakeformation:CreateLakeFormationOptIn",
      "lakeformation:DeleteLakeFormationOptIn",
      "lakeformation:ListLFTagExpressions",
      "lakeformation:GetLFTagExpression",
      "lakeformation:AddLFTagsToResource",
      "lakeformation:RemoveLFTagsFromResource",
      "lakeformation:GetDataAccess",
      "lambda:PutRuntimeManagementConfig",
      "macie2:ListManagedDataIdentifiers",
      "macie2:ListCustomDataIdentifiers",
      "macie2:GetFindings",
      "macie2:ListFindings",
      "macie2:GetFindingStatistics",
      "macie2:GetMacieSession",
      "macie2:ListClassificationJobs",
      "macie2:DescribeClassificationJob",
      "sqs:StartMessageMoveTask",
      "sqs:CancelMessageMoveTask",
      "sqs:ListMessageMoveTasks",
      "sqs:ReceiveMessage",
      "sqs:DeleteMessage",
      "sqs:GetQueueAttributes",
      "sqs:ListDeadLetterSourceQueues",
      "sqs:SendMessage",
      "sqs:PurgeQueue",
      "states:Describe*",
      "states:List*",
      "states:Stop*",
      "states:Start*",
      "states:RedriveExecution",
      "s3:PutBucketNotificationConfiguration",
      "s3:CreateJob",
      "s3:GetBucketOwnershipControls",
      "s3:PutObjectAcl",
      "s3:PutObjectTagging",
      "s3:UpdateJobStatus",
      "s3tables:*"
    ]
    resources = ["*"]
  }
  statement {
    sid       = "AirflowUIAccess"
    effect    = "Allow"
    actions   = ["airflow:CreateWebLoginToken"]
    resources = ["arn:aws:airflow:eu-west-1:${local.environment_management.account_ids["analytical-platform-data-production"]}:role/*/User"]
  }

  statement {
    sid     = ""
    effect  = "Allow"
    actions = ["iam:PassRole"]
    resources = [
      "arn:aws:iam::${local.environment_management.account_ids["analytical-platform-data-production"]}:role/data-first-data-science",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-production"]}:role/glue-notebook-role-tf",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-test"]}:role/AWSS3BucketReplication*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-preproduction"]}:role/AWSS3BucketReplication*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-production"]}:role/AWSS3BucketReplication*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-development"]}:role/emds-gdpr-*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-preproduction"]}:role/emds-gdpr-*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-production"]}:role/emds-gdpr-*",
      "arn:aws:iam::${local.environment_management.account_ids["electronic-monitoring-data-test"]}:role/emds-gdpr-*"
    ]
  }

  statement {
    sid       = "AllowAssumeAnalyticalPlatformDataEngineeringStateAccessRole"
    effect    = "Allow"
    actions   = ["sts:AssumeRole"]
    resources = ["arn:aws:iam::${local.environment_management.account_ids["analytical-platform-management-production"]}:role/data-engineering-state-access"]
  }
}

# analytics engineering policy (some s3 + glue + athena + lakeformation)
resource "aws_iam_policy" "analytics_engineering" {
  provider = aws.workspace
  name     = "analytics_engineering_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.analytics_engineering.json
}

data "aws_iam_policy_document" "analytics_engineering" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "AnalyticsEngineeringAllow"
    effect = "Allow"
    actions = [
      "glue:Batch*Partition",
      "glue:CreateDatabase",
      "glue:CreatePartition",
      "glue:CreateTable",
      "glue:UpdateDatabase",
      "glue:UpdatePartition",
      "glue:UpdateTable",
      "glue:Get*",
      "glue:List*",
      "glue:TagResource",
      "glue:UntagResource",
      "glue:SearchTables",
      "lakeformation:ListLFTagExpressions",
      "lakeformation:GetLFTagExpression",
      "lakeformation:AddLFTagsToResource",
      "lakeformation:RemoveLFTagsFromResource",
      "lakeformation:GetDataAccess",
      "lakeformation:GetResourceLFTags",
      "lakeformation:GetLFTag",
      "lakeformation:ListLFTags"
    ]
    resources = ["*"]
  }
}

# analytics engineering athena additional policy
resource "aws_iam_policy" "analytics_engineering_athena_additional" {
  provider = aws.workspace
  name     = "analytics_engineering_athena_additional_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.analytics_engineering_athena_additional.json
}

data "aws_iam_policy_document" "analytics_engineering_athena_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "AthenaQueryResultsBucketAllow"
    effect = "Allow"
    actions = [
      "s3:GetBucketLocation",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
    ]
    resources = [
      "arn:aws:s3:::dpr-working-production",
      "arn:aws:s3:::dpr-structured-historical-production",
      "arn:aws:s3:::dpr-working-preproduction",
      "arn:aws:s3:::dpr-structured-historical-preproduction"
    ]
  }
  statement {
    sid    = "AthenaQueryResultsObjectAllow"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:ListMultipartUploadParts",
      "s3:AbortMultipartUpload",
      "s3:PutObject",
    ]
    resources = [
      "arn:aws:s3:::dpr-working-production/analytics/*",
      "arn:aws:s3:::dpr-structured-historical-production/*",
      "arn:aws:s3:::dpr-working-preproduction/analytics/*",
      "arn:aws:s3:::dpr-structured-historical-preproduction/*"
    ]
  }
  statement {
    sid    = "AthenaS3ObjectAllow"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = [
      "arn:aws:s3:::dpr-working-production/analytics/*",
      "arn:aws:s3:::dpr-structured-historical-production/*",
      "arn:aws:s3:::dpr-working-preproduction/analytics/*",
      "arn:aws:s3:::dpr-structured-historical-preproduction/*"
    ]
  }
  statement {
    sid    = "AthenaDprKmsAllow"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:DescribeKey",
    ]
    resources = local.analytics_engineering_kms_key_arns
    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["s3.eu-west-2.amazonaws.com"]
    }
  }
}

# quicksight administrator policy (IAM permissions needed to manage QuickSight subscription)
# ref: https://docs.aws.amazon.com/quicksight/latest/user/iam-policy-examples.html#security_iam_conosole-administration
resource "aws_iam_policy" "quicksight_administrator" {
  provider = aws.workspace
  name     = "quicksight_administrator_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.quicksight_administrator_additional.json
}

data "aws_iam_policy_document" "quicksight_administrator_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "QuickSightConsoleAdmin"
    effect = "Allow"

    actions = [
      "athena:ListDataCatalogs",
      "athena:GetDataCatalog",
      "ds:AuthorizeApplication",
      "ds:UnauthorizeApplication",
      "ds:CheckAlias",
      "ds:CreateAlias",
      "ds:DescribeDirectories",
      "ds:DescribeTrusts",
      "ds:DeleteDirectory",
      "ds:CreateIdentityPoolDirectory",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:ListAttachedRolePolicies",
      "iam:GetPolicy",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicyVersion",
      "iam:GetPolicyVersion",
      "iam:ListPolicyVersions",
      "iam:DeleteRole",
      "iam:CreateRole",
      "iam:GetRole",
      "iam:ListRoles",
      "iam:CreatePolicy",
      "iam:ListEntitiesForPolicy",
      "iam:ListPolicies",
      "kms:Decrypt",
      "organizations:DescribeOrganization",
      "quicksight:*",
      "s3:ListAllMyBuckets",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:ListSecret*",
      "sso:DescribeApplication",
      "sso:DescribeInstance",
      "sso:CreateApplication",
      "sso:PutApplicationAuthenticationMethod",
      "sso:PutApplicationGrant",
      "sso:DeleteApplication",
      "sso:GetProfile",
      "sso:CreateApplicationAssignment",
      "sso:DeleteApplicationAssignment",
      "sso:ListInstances",
      "sso:DescribeRegisteredRegions"
    ]

    resources = ["*"]
  }
}

# policy for the platform engineer role
resource "aws_iam_policy" "platform_engineer_admin" {
  provider = aws.workspace
  name     = "platform_engineer_admin_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.platform_engineer_additional_additional.json
}

data "aws_iam_policy_document" "platform_engineer_additional_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  #checkov:skip=CKV2_AWS_40
  statement {
    sid    = "PlatformEngineerAdmin"
    effect = "Allow"
    actions = [
      "acm:*",
      "acm-pca:*",
      "airflow:*",
      "apigateway:*",
      "application-autoscaling:*",
      "appstream:*",
      "aps:*",
      "athena:*",
      "autoscaling:*",
      "aws-marketplace:ViewSubscriptions",
      "backup:*",
      "bedrock:*",
      "ce:*",
      "cloudformation:*",
      "cloudfront:*",
      "cloudtrail:*",
      "cloudwatch:*",
      "codebuild:*",
      "codedeploy:*",
      "codepipeline:*",
      "cognito-identity:*",
      "cognito-idp:*",
      "cur:DescribeReportDefinitions",
      "datasync:*",
      "dbqms:*",
      "discovery:*",
      "detective:*",
      "dlm:*",
      "dms:*",
      "drs:*",
      "ds:*",
      "ds-data:*",
      "dynamodb:*",
      "ebs:*",
      "ec2:*",
      "ec2-instance-connect:*",
      "ecr-public:*",
      "ecr:*",
      "ecs:*",
      "eks:*",
      "elasticache:*",
      "elasticfilesystem:*",
      "elasticloadbalancing:*",
      "events:*",
      "glacier:*",
      "glue:*",
      "grafana:*",
      "guardduty:*",
      "iam:*",
      "identitystore:*",
      "kinesis:*",
      "kinesisanalytics:*",
      "kms:*",
      "lakeformation:*",
      "lambda:*",
      "logs:*",
      "mgh:*",
      "mgn:*",
      "migrationhub-strategy:*",
      "networkflowmonitor:*",
      "networkmonitor:*",
      "network-firewall:*",
      "oam:*",
      "organizations:DescribeOrganization",
      "quicksight:*",
      "ram:*",
      "rds-data:*",
      "rds-db:*",
      "rds:*",
      "redshift-data:*",
      "redshift-serverless:*",
      "redshift:*",
      "rhelkb:GetRhelURL",
      "route53:*",
      "route53profiles:*",
      "s3:*",
      "sagemaker:*",
      "scheduler:*",
      "secretsmanager:*",
      "servicequotas:*",
      "ses:*",
      "sns:*",
      "sqs:*",
      "sqlworkbench:*",
      "ssm:*",
      "ssm-guiconnect:*",
      "sso:*",
      "states:*",
      "sts:*",
      "support:*",
      "support-console:*",
      "sustainability:*",
      "textract:*",
      "tiros:*",
      "transfer:*",
      "vpce:*",
      "wafv2:*",
      "wellarchitected:*",
      "workspaces-web:*"
    ]
    resources = ["*"]
  }

}

# sandbox policy - member SSO and collaborators, development accounts only
resource "aws_iam_policy" "sandbox" {
  provider = aws.workspace
  name     = "sandbox_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.sandbox_additional.json
}
##checks being skipped until policy has been amended##
data "aws_iam_policy_document" "sandbox_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV2_AWS_40
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  # added as a source document to ease retirement
  statement {
    sid    = "sandboxAllow"
    effect = "Allow"
    actions = [
      "acm-pca:*",
      "acm:*",
      "airflow:*",
      "apigateway:*",
      "application-autoscaling:*",
      "appstream:*",
      "athena:*",
      "autoscaling:*",
      "aws-marketplace:ViewSubscriptions",
      "backup:*",
      "batch:*",
      "cloudformation:*",
      "cloudfront:*",
      "cloudwatch:*",
      "codebuild:ImportSourceCredentials",
      "codebuild:PersistOAuthToken",
      "codedeploy:*",
      "cognito-identity:*",
      "cognito-idp:*",
      "cur:DescribeReportDefinitions",
      "datasync:*",
      "dbqms:*",
      "dlm:*",
      "dms:*",
      "drs:*",
      "ds-data:Describe*",
      "ds-data:List*",
      "ds-data:Search*",
      "ds:*Tags*",
      "ds:AccessDSData",
      "ds:CancelSchemaExtension",
      "ds:CheckAlias",
      "ds:ConnectDirectory",
      "ds:CreateAlias",
      "ds:CreateComputer",
      "ds:CreateDirectory",
      "ds:CreateLogSubscription",
      "ds:CreateMicrosoftAD",
      "ds:CreateSnapshot",
      "ds:Delete*",
      "ds:Deregister*",
      "ds:Describe*",
      "ds:Disable*",
      "ds:Enable*",
      "ds:List*",
      "ds:RegisterCertificate",
      "ds:RegisterEventTopic",
      "ds:ResetUserPassword",
      "ds:RestoreFromSnapshot",
      "ds:StartSchemaExtension",
      "ds:Update*",
      "dynamodb:*",
      "ebs:*",
      "ec2-instance-connect:SendSerialConsoleSSHPublicKey",
      "ec2:*Address*",
      "ec2:*CapacityReservation*",
      "ec2:*Ebs*",
      "ec2:*Event*",
      "ec2:*Fleet*",
      "ec2:*IdFormat*",
      "ec2:*Image*",
      "ec2:*Instance*",
      "ec2:*KeyPair*",
      "ec2:*LaunchTemplate*",
      "ec2:*NetworkInterface*",
      "ec2:*PlacementGroup*",
      "ec2:*SecurityGroup*",
      "ec2:*SerialConsole*",
      "ec2:*Snapshot*",
      "ec2:*Spot*",
      "ec2:*Tags*",
      "ec2:*Volume*",
      "ec2:Describe*",
      "ec2:Get*",
      "ec2:SendDiagnosticInterrupt",
      "ecr-public:*",
      "ecr:*",
      "ecs:*",
      "eks:AccessKubernetesApi",
      "eks:Describe*",
      "eks:List*",
      "elasticache:*",
      "elasticfilesystem:*",
      "elasticloadbalancing:*",
      "events:*",
      "execute-api:Invoke",
      "firehose:*",
      "fis:*",
      "glacier:*",
      "glue:*",
      "guardduty:*",
      "iam:*",
      "identitystore:DescribeUser",
      "kinesis:*",
      "kinesisanalytics:*",
      "kms:*",
      "lakeformation:*",
      "lambda:*",
      "logs:*",
      "macie2:*",
      "mgh:*",
      "mgn:*",
      "organizations:Describe*",
      "organizations:List*",
      "quicksight:*",
      "rds-data:*",
      "rds-db:*",
      "rds:*",
      "redshift-data:*",
      "redshift-serverless:*",
      "redshift:*",
      "rhelkb:GetRhelURL",
      "route53:*",
      "route53profiles:*",
      "s3:*",
      "sagemaker:*",
      "scheduler:*",
      "secretsmanager:*",
      "securityhub:BatchUpdateFindings",
      "ses:*",
      "sns:*",
      "sqlworkbench:*",
      "sqs:*",
      "ssm-guiconnect:*",
      "ssm-quicksetup:*",
      "ssm:*",
      "sso:ListDirectoryAssociations",
      "states:*",
      "support:*",
      "support-console:*",
      "textract:*",
      "transfer:*",
      "transform:*",
      "wafv2:*",
      "wellarchitected:*",
      "workspaces-web:*",
      "workspaces:*"
    ]
    resources = ["*"]
  }
  statement {
    sid = "sandboxSSOAllow"
    actions = [
      "sso:CreateApplicationAssignment"
    ]
    effect = "Allow"
    # This allows the sandbox role to update QuickSight groups which are linked to Identity Center

    resources = [
      "arn:aws:sso::${local.environment_management.aws_organizations_root_account_id}:application/ssoins-7535d9af4f41fb26/*"
    ]
  }

  statement {
    sid    = "sandboxCodeConnectionsAllow"
    effect = "Allow"
    actions = [
      "codeconnections:UseConnection",
      "codeconnections:StartOAuthHandshake"
    ]
    resources = [
      "arn:aws:codestar-connections:*:*:connection/*",
      "arn:aws:codeconnections:*:*:connection/*"
    ]
  }
}


# migration policy - member SSO and collaborators
# developer role plus additional migration permissions
resource "aws_iam_policy" "migration" {
  provider = aws.workspace
  name     = "migration_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.migration_additional.json
}

data "aws_iam_policy_document" "migration_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "migrationAllow"
    effect = "Allow"
    actions = [
      "datasync:*",
      "discovery:*",
      "dms:*",
      "drs:*",
      "mgh:*",
      "mgn:*",
      "migrationhub-strategy:*",
      "ssm:*",
      "ssm-guiconnect:*",
      "sts:DecodeAuthorizationMessage"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "iamOnUsersAllow"
    effect = "Allow"
    actions = [
      "iam:CreateAccessKey",
      "iam:DeleteAccessKey",
      "iam:GetAccessKeyLastUsed",
      "iam:GetUser",
      "iam:ListAccessKeys",
      "iam:UpdateAccessKey"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "migrationPassRole"
    effect = "Allow"
    actions = [
      "iam:GetRole",
      "iam:PassRole"
    ]
    resources = ["arn:aws:iam::*:role/service-role/AWSApplicationMigrationConversionServerRole"]
  }
}

# instance access - member SSO and collaborators
resource "aws_iam_policy" "instance-access" {
  provider = aws.workspace
  name     = "instance_access_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.instance-access-document.json
}

# cut down version of instance-management policy
# Use instance-access-policy tag on resources to control access:
#   tag doesn't exist = s3 put; no secret access;  ec2 ssm full access
#   "none"            = s3 put; no secret access;  no ec2 ssm access
#   "limited"         = s3 put; read-only  secret; ec2 ssm ssh/port-forwarding only
#   "full"            = s3 put; read-write secret; ec2 ssm full access; ec2 sso local admin

data "aws_iam_policy_document" "instance-access-document" {
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  source_policy_documents = [data.aws_iam_policy_document.common_statements.json]
  statement {
    sid    = "InstanceAccess"
    effect = "Allow"
    actions = [
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "ec2:GetPasswordData",
      "kms:Decrypt*",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "rhelkb:GetRhelURL",
      "s3:PutObject",
      "ssm-guiconnect:*",
    ]
    resources = ["*"]
  }
  statement {
    sid    = "SecretsManagerGet"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "secretsmanager:ResourceTag/instance-access-policy"
      values   = ["limited"]
    }
  }
  statement {
    sid    = "SecretsManagerPut"
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:PutSecretValue",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "secretsmanager:ResourceTag/instance-access-policy"
      values   = ["full"]
    }
  }
  statement {
    sid    = "SSMStartSessionPortForwarding"
    effect = "Allow"
    actions = [
      "ssm:StartSession"
    ]
    resources = [
      "arn:aws:ec2:*:*:instance/*",
      "arn:aws:ssm:*:*:managed-instance/*",
      "arn:aws:ssm:*:*:document/AWS-StartPortForwardingSession",
    ]
    condition {
      test     = "BoolIfExists"
      variable = "ssm:SessionDocumentAccessCheck"
      values   = ["true"]
    }
    condition {
      test     = "StringEqualsIfExists"
      variable = "ssm:resourceTag/instance-access-policy"
      values   = ["limited"] # doesn't work as expected with granular tags, e.g. use ssh/portforward
    }
  }
  statement {
    sid    = "SSMStartSessionSSH"
    effect = "Allow"
    actions = [
      "ssm:StartSession"
    ]
    resources = [
      "arn:aws:ec2:*:*:instance/*",
      "arn:aws:ssm:*:*:managed-instance/*",
      "arn:aws:ssm:*:*:document/AWS-StartSSHSession",
    ]
    condition {
      test     = "BoolIfExists"
      variable = "ssm:SessionDocumentAccessCheck"
      values   = ["true"]
    }
    condition {
      test     = "StringEqualsIfExists"
      variable = "ssm:resourceTag/instance-access-policy"
      values   = ["limited"]
    }
  }
  statement {
    sid    = "SSMStartSession"
    effect = "Allow"
    actions = [
      "ssm:StartSession"
    ]
    resources = [
      "arn:aws:ec2:*:*:instance/*",
      "arn:aws:ssm:*:*:managed-instance/*",
    ]
    condition {
      test     = "StringEqualsIfExists"
      variable = "ssm:resourceTag/instance-access-policy"
      values   = ["full"]
    }
  }

  statement {
    sid    = "SSMTerminateResumeSession"
    effect = "Allow"
    actions = [
      "ssm:TerminateSession",
      "ssm:ResumeSession"
    ]
    resources = [
      "arn:aws:ssm:*:*:session/$${aws:userid}-*"
    ]
    condition {
      test     = "StringEquals"
      variable = "ssm:SessionOwner"
      values   = ["$${aws:userid}"]
    }
  }

  statement {
    sid    = "SSMSendCommand"
    effect = "Allow"
    actions = [
      "ssm:SendCommand",
    ]
    resources = [
      "arn:aws:ec2:*:*:instance/*",
      "arn:aws:ssm:*:*:managed-instance/*",
      "arn:aws:ssm:*:*:document/AWSSSO-CreateSSOUser"
    ]
    condition {
      test     = "BoolIfExists"
      variable = "ssm:SessionDocumentAccessCheck"
      values   = ["true"]
    }
    condition {
      test     = "StringEqualsIfExists"
      variable = "ssm:resourceTag/instance-access-policy"
      values   = ["full"]
    }
  }
}

# instance management - member SSO and collaborators
resource "aws_iam_policy" "instance-management" {
  provider = aws.workspace
  name     = "instance_management_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.instance-management-document.json
}


data "aws_iam_policy_document" "instance-management-document" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "ABACEc2Deny"
    effect = "Deny"
    actions = [
      "*"
    ]
    resources = ["*"]
    condition {
      test     = "ForAnyValue:StringNotLike"
      variable = "aws:PrincipalTag/github_team"

      values = [
        "*:$${aws:ResourceTag/Owner}:*",
        "$${aws:ResourceTag/Owner}:*",
        "*:$${aws:ResourceTag/Owner}"
      ]
    }
    condition {
      test     = "Null"
      variable = "aws:ResourceTag/Owner"
      values = [
        "False"
      ]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalAccount"

      values = [
        local.environment_management.account_ids["core-shared-services-production"]
      ]
    }
  }
  statement {
    sid    = "databaseAllowNull"
    effect = "Allow"
    actions = [
      "application-autoscaling:ListTagsForResource",
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "autoscaling:SetDesiredCapacity",
      "autoscaling:StartInstanceRefresh",
      "autoscaling:UpdateAutoScalingGroup",
      "aws-marketplace:ViewSubscriptions",
      "ds:*Snapshot*",
      "ds:*Tags*",
      "ds:ResetUserPassword",
      "ec2:AttachVolume",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:Connect",
      "ec2:CopyImage",
      "ec2:CopySnapshot",
      "ec2:CreateImage",
      "ec2:CreateSnapshot",
      "ec2:CreateSnapshots",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "ec2:DescribeAccountAttributes",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceAttribute",
      "ec2:DescribeInstanceStatus",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeInstances",
      "ec2:DescribeRegions",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeSubnets",
      "ec2:DescribeTags",
      "ec2:DescribeVolumes",
      "ec2:DescribeVpcs",
      "ec2:DetachVolume",
      "ec2:GetConsoleOutput",
      "ec2:ModifyImageAttribute",
      "ec2:ModifyInstanceAttribute",
      "ec2:ModifySnapshotAttribute",
      "ec2:RebootInstances",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:RunInstances",
      "ec2:StartInstances",
      "ec2:StopInstances",
      "ec2:TerminateInstances",
      "ecs:DescribeServices",
      "ecs:ListServices",
      "ecs:UpdateService",
      "identitystore:DescribeUser",
      "kms:Decrypt*",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*",
      "rds:AddTagsToResource",
      "rds:CopyDBClusterSnapshot",
      "rds:CopyDBSnapshot",
      "rds:CreateDBClusterSnapshot",
      "rds:CreateDBSnapshot",
      "rds:DescribeDBInstances",
      "rds:RebootDB*",
      "rds:StartDBInstance",
      "rds:StopDBInstance",
      "rhelkb:GetRhelURL",
      "s3:Get*",
      "s3:List*",
      "s3:PutObject",
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetSecretValue",
      "secretsmanager:ListSecret*",
      "ssm:*",
      "ssm-guiconnect:*",
      "sso:ListDirectoryAssociations",
      "support:*",
      "support-console:*"
    ]

    resources = ["*"]

  }
  statement {
    sid    = "SecretsManagerPut"
    effect = "Allow"
    actions = [
      "secretsmanager:PutSecretValue",
    ]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "secretsmanager:ResourceTag/instance-management-policy"
      values   = ["full"]
    }
  }

  statement {
    sid    = "snsAllow"
    effect = "Allow"
    actions = [
      "sns:Publish"
    ]
    resources = ["arn:aws:sns:*:*:Automation*"]
  }

  statement {
    sid    = "lambdaAllow"
    effect = "Allow"
    actions = [
      "lambda:InvokeFunction"
    ]
    resources = ["arn:aws:lambda:*:*:function:Automation*"]
  }

  statement {
    sid    = "coreSharedServicesCreateGrantAllow"
    effect = "Allow"
    actions = [
      "kms:CreateGrant"
    ]
    resources = ["arn:aws:kms:*:${local.environment_management.account_ids["core-shared-services-production"]}:key/*"]
    condition {
      test     = "Bool"
      variable = "kms:GrantIsForAWSResource"
      values   = ["true"]
    }
  }
}

# reporting-operations policy
resource "aws_iam_policy" "reporting-operations" {
  provider = aws.workspace
  name     = "reporting_operations_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.reporting-operations.json
}


data "aws_iam_policy_document" "reporting-operations" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356:
  statement {
    sid    = "reportingOperationsAllow"
    effect = "Allow"
    actions = [
      "dms:DescribeReplicationInstances",
      "dms:DescribeReplicationTasks",
      "dms:ModifyReplicationTask",
      "dms:StartReplicationTaskAssessmentRun",
      "dms:StartReplicationTask",
      "dms:StopReplicationTask",
      "dms:TestConnection",
      "dms:ReloadTables",
      "dms:RebootReplicationInstance",
      "sqlworkbench:CreateFolder",
      "sqlworkbench:PutTab",
      "sqlworkbench:BatchDeleteFolder",
      "sqlworkbench:DeleteTab",
      "sqlworkbench:GenerateSession",
      "sqlworkbench:GetAccountInfo",
      "sqlworkbench:GetAccountSettings",
      "sqlworkbench:GetUserInfo",
      "sqlworkbench:GetUserWorkspaceSettings",
      "sqlworkbench:PutUserWorkspaceSettings",
      "sqlworkbench:ListConnections",
      "sqlworkbench:ListFiles",
      "sqlworkbench:ListTabs",
      "sqlworkbench:UpdateFolder",
      "sqlworkbench:ListRedshiftClusters",
      "sqlworkbench:DriverExecute",
      "sqlworkbench:ListTaggedResources",
      "sqlworkbench:ListQueryExecutionHistory",
      "sqlworkbench:GetQueryExecutionHistory",
      "sqlworkbench:ListNotebooks",
      "sqlworkbench:GetSchemaInference",
      "sqlworkbench:CreateAccount",
      "sqlworkbench:TagResource",
      "sqlworkbench:CreateConnection",
      "sqlworkbench:GetConnection",
      "sqlworkbench:UpdateConnection",
      "sqlworkbench:GetAutocompletionMetadata",
      "sqlworkbench:GetAutocompletionResource",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret",
      "secretsmanager:List*",
      "athena:GetDatabase",
      "athena:GetDataCatalog",
      "athena:GetTableMetadata",
      "athena:ListDatabases",
      "athena:ListDataCatalogs",
      "athena:ListTableMetadata",
      "athena:ListWorkGroups",
      "athena:GetQueryExecution",
      "athena:GetQueryResults",
      "athena:GetWorkGroup",
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "s3:List*",
      "s3:Get*",
      "s3:PutObject",
      "kms:Encrypt*",
      "kms:Decrypt*",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "ec2:DescribeInstances",
      "ec2:DescribeImages",
      "ec2:DescribeInstanceTypes",
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "glue:CreateDatabase",
      "glue:CreateTable",
      "glue:GetTables",
      "glue:GetPartitions",
      "glue:BatchGetPartition",
      "glue:GetDatabases",
      "glue:GetTable",
      "glue:GetDatabase",
      "glue:GetPartition",
      "glue:StartJobRun",
      "glue:BatchStopJobRun",
      "glue:ResetJobBookmark",
      "glue:UpdateJob",
      "glue:UseGlueStudio",
      "glue:GetJobs",
      "glue:GetJobRun",
      "glue:GetJobRuns",
      "glue:StartTrigger",
      "glue:StopTrigger",
      "glue:GetConnection",
      "glue:GetConnections",
      "logs:DescribeLogStreams",
      "logs:GetLogEvents",
      "dynamodb:BatchGet*",
      "dynamodb:DescribeStream",
      "dynamodb:DescribeTable",
      "dynamodb:Get*",
      "dynamodb:Query",
      "dynamodb:Scan",
      "redshift:*",
      "redshift-data:*",
      "redshift-serverless:*",
      "kinesis:Get*",
      "kinesis:DescribeStreamSummary",
      "kinesis:ListStreams",
      "kinesis:PutRecord",
      "kinesis:CreateStream",
      "cloudwatch:GetDashboard",
      "cloudwatch:ListDashboards",
      "states:StartExecution",
      "states:StopExecution",
      "states:RedriveExecution",
      "scheduler:UpdateSchedule",
      "kinesisanalytics:StartApplication",
      "kinesisanalytics:StopApplication",
      "kinesisanalytics:CreateApplicationSnapshot",
      "kinesisanalytics:List*",
      "kinesisanalytics:Describe*",
      "kinesisanalytics:DiscoverInputSchema",
      "kinesisanalytics:RollbackApplication",
      "lambda:InvokeFunction",
      "events:PutRule",
      "events:PutTargets",
      "events:RemoveTargets"
    ]
    resources = ["*"]
  }

  statement {
    actions   = ["iam:PassRole"]
    effect    = "Allow"
    resources = ["*"]
  }

  statement {
    sid    = "allowAssumeRedshiftServerlessServiceRole"
    effect = "Allow"
    actions = [
      "sts:AssumeRole"
    ]
    resources = ["arn:aws:iam::${local.environment_management.account_ids[terraform.workspace]}:role/Redshift-Serverless-Service:Role"]
  }

  statement {
    effect = "Allow"
    actions = [
      "secretsmanager:CreateSecret",
      "secretsmanager:GetSecretValue",
      "secretsmanager:DeleteSecret",
      "secretsmanager:TagResource"
    ]
    resources = ["arn:aws:secretsmanager:*:*:sqlworkbench!*"]
  }

}


data "aws_iam_policy_document" "powerbi_user_additional" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_107
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    effect = "Allow"
    resources = [
      "arn:aws:s3:::alpha-everyone/*",
      "arn:aws:s3:::alpha-postcodes/database/postcodes/*",
      "arn:aws:s3:::alpha-postcodes/database/names/*",
      "arn:aws:s3:::mojap-derived-tables/prod/models/*",
      "arn:aws:s3:::mojap-derived-tables/dev/models/*",
      "arn:aws:s3:::mojap-derived-tables/seeds/*"
    ]
    actions = [
      "s3:GetObject",
      "s3:GetObjectAcl",
      "s3:GetObjectVersion"
    ]
    sid = "S3ReadOnly"
  }

  statement {
    actions = [
      "s3:ListBucket",
      "s3:ListAllMyBuckets",
      "s3:GetBucketLocation"
    ]
    effect = "Allow"
    resources = [
      "arn:aws:s3:::alpha-everyone",
      "arn:aws:s3:::alpha-postcodes",
      "arn:aws:s3:::dbt-query-dump",
      "arn:aws:s3:::mojap-derived-tables",
      "arn:aws:s3:::alpha-athena-query-dump",
      "arn:aws:s3:::mojap-athena-query-dump",
      "arn:aws:s3:::alpha-everyone/*",
      "arn:aws:s3:::alpha-postcodes/database/postcodes/*",
      "arn:aws:s3:::alpha-postcodes/database/names/*",
      "arn:aws:s3:::mojap-derived-tables/prod/models/*",
      "arn:aws:s3:::mojap-derived-tables/dev/models/*",
      "arn:aws:s3:::mojap-derived-tables/seeds/*"
    ]
    sid = "List"
  }

  statement {
    effect    = "Allow"
    resources = ["arn:aws:s3:::aws-athena-query-results-*"]
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
    sid = "ReadWriteQueryResults"
  }

  statement {
    effect = "Allow"
    resources = [
      "arn:aws:s3:::alpha-athena-query-dump/$${aws:userid}/*",
      "arn:aws:s3:::mojap-athena-query-dump/$${aws:userid}/*"
    ]
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject"
    ]
    sid = "ReadWriteQueryDump"
  }

  statement {
    sid       = "AllowReadAthenaGlue"
    effect    = "Allow"
    resources = ["*"]
    actions = [
      "athena:BatchGetNamedQuery",
      "athena:BatchGetQueryExecution",
      "athena:GetNamedQuery",
      "athena:GetQueryExecution",
      "athena:GetQueryResults",
      "athena:GetQueryResultsStream",
      "athena:GetWorkGroup",
      "athena:ListNamedQueries",
      "athena:ListWorkGroups",
      "athena:StartQueryExecution",
      "athena:StopQueryExecution",
      "athena:CancelQueryExecution",
      "athena:GetCatalogs",
      "athena:GetExecutionEngine",
      "athena:GetExecutionEngines",
      "athena:GetNamespace",
      "athena:GetNamespaces",
      "athena:GetTable",
      "athena:GetTables",
      "athena:RunQuery",
      "glue:GetDatabase",
      "glue:GetDatabases",
      "glue:GetTable",
      "glue:GetTables",
      "glue:GetPartition",
      "glue:GetPartitions",
      "glue:BatchGetPartition",
      "glue:GetCatalogImportStatus",
      "glue:GetUserDefinedFunction",
      "glue:GetUserDefinedFunctions"
    ]
  }

  statement {
    sid       = "AllowGetPutObject"
    effect    = "Allow"
    resources = ["arn:aws:s3:::aws-athena-query-results-593291632749-eu-west-1/*"]
    actions = [
      "s3:GetObject",
      "s3:PutObject"
    ]
  }

  statement {
    effect    = "Allow"
    resources = ["*"]
    actions = [
      "ssm:*"
    ]
  }

}

resource "aws_iam_policy" "powerbi_user" {
  provider = aws.workspace
  name     = "powerbi_user"
  path     = "/"
  policy   = data.aws_iam_policy_document.powerbi_user_additional.json
}

resource "aws_iam_policy" "fleet-manager-policy" {
  provider = aws.workspace
  name     = "fleet_manager_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.fleet-manager-document.json
}

data "aws_iam_policy_document" "fleet-manager-document" {
  #checkov:skip=CKV_AWS_111 Needs to access multiple resources and the policy is attached to a role that is scoped to a specific account
  #checkov:skip=CKV_AWS_356 Needs to access multiple resources and the policy is attached to a role that is scoped to a specific account

  statement {
    sid    = "FleetManagerAllow"
    effect = "Allow"
    actions = [
      "ssm:DescribeSessions",
      "ec2:DescribeTags",
      "ec2:DescribeInstances",
      "ssm-guiconnect:StartConnection",
      "ssm-guiconnect:GetConnection",
      "ssm:StartSession"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "s3_upload_policy" {
  provider = aws.workspace
  name     = "s3_upload_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.s3_upload_policy_document.json
}


data "aws_iam_policy_document" "s3_upload_policy_document" {
  statement {
    sid    = "AllowS3Upload"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:GetBucketOwnershipControls",
      "s3:ListBucket",
      "s3:ListBucketVersions",
      "s3:PutObject"
    ]
    resources = [
      data.aws_s3_bucket.mod_platform_artefact.arn,
      "${data.aws_s3_bucket.mod_platform_artefact.arn}/*"
    ]
  }
  statement {
    #checkov:skip=CKV_AWS_111 ListAliases only supports a wildcard
    #checkov:skip=CKV_AWS_356 ListAliases only supports a wildcard
    sid    = "AllowS3UploadKms"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*",
      "kms:DescribeKey",
      "kms:ListAliases"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "ssm_session_access" {
  provider = aws.workspace
  name     = "ssm_session_access_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.ssm_session_access.json
}

data "aws_iam_policy_document" "ssm_session_access" {
  #checkov:skip=CKV_AWS_111 Needs to access multiple resources and the policy is attached to a role that is scoped to a specific account
  #checkov:skip=CKV_AWS_356 Needs to access multiple resources and the policy is attached to a role that is scoped to a specific account

  statement {
    sid     = "AllowStartSessionOnEC2Instances"
    effect  = "Allow"
    actions = ["ssm:StartSession"]
    resources = [
      "arn:aws:ec2:*:*:instance/*",
      "arn:aws:ssm:*:*:document/AWS-StartPortForwardingSessionToRemoteHost",
      "arn:aws:ssm:*:*:document/SSM-SessionManagerRunShell"
    ]
  }

  statement {
    sid    = "AllowManageOwnSessions"
    effect = "Allow"
    actions = [
      "ssm:TerminateSession",
      "ssm:ResumeSession"
    ]
    resources = ["arn:aws:ssm:*:*:session/$${aws:username}-*"]
  }

  statement {
    sid    = "AllowDescribeForSessionManagement"
    effect = "Allow"
    actions = [
      "ssm:DescribeSessions",
      "ssm:GetConnectionStatus",
      "ssm:DescribeInstanceProperties",
      "ec2:DescribeInstances"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "data_scientist" {
  provider = aws.workspace
  name     = "data_scientist_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.data_scientist.json
}

data "aws_iam_policy_document" "data_scientist" {
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_356
  statement {
    sid    = "EventBridgeAndSchedulerPermissions"
    effect = "Allow"
    actions = [
      "events:DeleteRule",
      "events:DescribeApiDestination",
      "events:DescribeArchive",
      "events:DescribeConnection",
      "events:DescribeEndpoint",
      "events:DescribeEventBus",
      "events:DescribeEventSource",
      "events:DescribeReplay",
      "events:DescribeRule",
      "events:ListApiDestinations",
      "events:ListArchives",
      "events:ListConnections",
      "events:ListEndpoints",
      "events:ListEventBuses",
      "events:ListEventSources",
      "events:ListReplays",
      "events:ListRuleNamesByTarget",
      "events:ListRules",
      "events:ListTargetsByRule",
      "events:PutRule",
      "events:PutTargets",
      "events:RemoveTargets",
      "events:TestEventPattern",
      "pipes:DescribePipe",
      "pipes:ListPipes",
      "pipes:ListTagsForResource",
      "scheduler:GetSchedule",
      "scheduler:GetScheduleGroup",
      "scheduler:ListScheduleGroups",
      "scheduler:ListSchedules",
      "scheduler:ListTagsForResource",
      "schemas:DescribeCodeBinding",
      "schemas:DescribeDiscoverer",
      "schemas:DescribeRegistry",
      "schemas:DescribeSchema",
      "schemas:ExportSchema",
      "schemas:GetCodeBindingSource",
      "schemas:GetDiscoveredSchema",
      "schemas:GetResourcePolicy",
      "schemas:ListDiscoverers",
      "schemas:ListRegistries",
      "schemas:ListSchemaVersions",
      "schemas:ListSchemas",
      "schemas:ListTagsForResource",
      "schemas:SearchSchemas",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "RedshiftServerlessAdditionalPermissions"
    effect = "Allow"
    actions = [
      "redshift-serverless:GetNamespace",
      "redshift-serverless:GetWorkgroup"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "S3ListBucketsAccess"
    effect = "Allow"
    actions = [
      "s3:ListAllMyBuckets"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "GlueReadOnlyForAthena"
    effect = "Allow"
    actions = [
      "glue:GetDatabase",
      "glue:GetTable",
      "glue:GetPartition",
      "glue:GetPartitions",
      "glue:GetConnection",
      "glue:ListDatabases",
      "glue:ListTables",
      "glue:ListConnections"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "LakeFormationGetDataAccess"
    effect = "Allow"
    actions = [
      "lakeformation:GetDataAccess"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "EMAthenaQueryResultsBucketAccess"
    effect = "Allow"
    actions = [
      "s3:GetBucketLocation",
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads"
    ]
    resources = [
      "arn:aws:s3:::emds-*-athena-query-results-*"
    ]
  }

  statement {
    sid    = "EMAthenaQueryResultsObjectAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts"
    ]
    resources = [
      "arn:aws:s3:::emds-*-athena-query-results-*/*"
    ]
  }
}

# workspace user admin policy - member SSO and collaborators
# Full management of Amazon WorkSpaces resources, but only list/describe access to Directory Services.
resource "aws_iam_policy" "workspace_user_admin" {
  provider = aws.workspace
  name     = "workspace_user_admin_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.workspace_user_admin.json
}


data "aws_iam_policy_document" "workspace_user_admin" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "WorkspacesFullAccess"
    effect = "Allow"
    actions = [
      "workspaces:*",
      "workspaces-web:*",
      "workspaces-instances:*",
      "workdocs:*",
      "workmail:*"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DirectoryServicesListOnly"
    effect = "Allow"
    actions = [
      "ds:DescribeDirectories",
      "ds:DescribeTrusts",
      "ds:DescribeConditionalForwarders",
      "ds:DescribeDomainControllers",
      "ds:DescribeEventTopics",
      "ds:DescribeSharedDirectories",
      "ds:DescribeSnapshots",
      "ds:DescribeCertificate",
      "ds:DescribeLDAPSSettings",
      "ds:DescribeRegions",
      "ds:ListAuthorizedApplications",
      "ds:ListCertificates",
      "ds:ListIpRoutes",
      "ds:ListLogSubscriptions",
      "ds:ListSchemaExtensions",
      "ds:ListTagsForResource",
      "ds:GetDirectoryLimits",
      "ds:GetSnapshotLimits",
      "ds:CheckAlias"
    ]
    resources = ["*"]
  }
  statement {
    sid    = "Createsecret"
    effect = "Allow"
    actions = [
      "secretsmanager:CreateSecret",
      "secretsmanager:TagResource"
    ]
    resources = ["*"]
  }
  statement {
    sid    = "Ec2WorkspacesSupport"
    effect = "Allow"
    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeRouteTables",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeAccountAttributes",
      "ec2:CreateNetworkInterface",
      "ec2:DeleteNetworkInterface",
      "ec2:AttachNetworkInterface",
      "ec2:DetachNetworkInterface",
      "ec2:AssociateAddress",
      "ec2:DisassociateAddress",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "ec2:DescribeTags"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "KmsForWorkspaces"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "kms:ListAliases",
      "kms:ListKeys",
      "kms:CreateGrant"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "WorkspacesServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole"
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/workspaces.amazonaws.com/AWSServiceRoleForAmazonWorkSpaces",
      "arn:aws:iam::*:role/aws-service-role/workspaces-web.amazonaws.com/AWSServiceRoleForAmazonWorkSpacesWeb"
    ]
  }
}

# workspace admin policy - member SSO and collaborators
# Full management of Amazon WorkSpaces and broad (non-destructive account-level) management of Directory Services.
resource "aws_iam_policy" "workspace_admin" {
  provider = aws.workspace
  name     = "workspace_admin_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.workspace_admin.json
}


data "aws_iam_policy_document" "workspace_admin" {
  #checkov:skip=CKV_AWS_108
  #checkov:skip=CKV_AWS_109
  #checkov:skip=CKV_AWS_111
  #checkov:skip=CKV_AWS_110
  #checkov:skip=CKV_AWS_356: Needs to access multiple resources
  statement {
    sid    = "WorkspacesFullAccess"
    effect = "Allow"
    actions = [
      "workspaces:*",
      "workspaces-web:*",
      "workspaces-instances:*",
      "workdocs:*",
      "workmail:*"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "DirectoryServicesAdmin"
    effect = "Allow"
    actions = [
      "ds:AcceptSharedDirectory",
      "ds:AccessDSData",
      "ds:AddIpRoutes",
      "ds:AddRegion",
      "ds:AddTagsToResource",
      "ds:CancelSchemaExtension",
      "ds:CheckAlias",
      "ds:ConnectDirectory",
      "ds:CreateAlias",
      "ds:CreateComputer",
      "ds:CreateConditionalForwarder",
      "ds:CreateDirectory",
      "ds:CreateLogSubscription",
      "ds:CreateMicrosoftAD",
      "ds:CreateSnapshot",
      "ds:CreateTrust",
      "ds:DeleteConditionalForwarder",
      "ds:DeleteDirectory",
      "ds:DeleteLogSubscription",
      "ds:DeleteSnapshot",
      "ds:DeleteTrust",
      "ds:DeregisterCertificate",
      "ds:DeregisterEventTopic",
      "ds:Describe*",
      "ds:DisableClientAuthentication",
      "ds:DisableLDAPS",
      "ds:DisableRadius",
      "ds:DisableSso",
      "ds:EnableClientAuthentication",
      "ds:EnableLDAPS",
      "ds:EnableRadius",
      "ds:EnableSso",
      "ds:GetDirectoryLimits",
      "ds:GetSnapshotLimits",
      "ds:List*",
      "ds:RegisterCertificate",
      "ds:RegisterEventTopic",
      "ds:RejectSharedDirectory",
      "ds:RemoveIpRoutes",
      "ds:RemoveRegion",
      "ds:RemoveTagsFromResource",
      "ds:ResetUserPassword",
      "ds:RestoreFromSnapshot",
      "ds:ShareDirectory",
      "ds:StartSchemaExtension",
      "ds:UnshareDirectory",
      "ds:UpdateConditionalForwarder",
      "ds:UpdateNumberOfDomainControllers",
      "ds:UpdateRadius",
      "ds:UpdateTrust",
      "ds:VerifyTrust",
      "ds-data:*"
    ]
    resources = ["*"]
  }
  statement {
    sid    = "Createsecret"
    effect = "Allow"
    actions = [
      "secretsmanager:CreateSecret",
      "secretsmanager:TagResource"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "Ec2WorkspacesSupport"
    effect = "Allow"
    actions = [
      "ec2:DescribeVpcs",
      "ec2:DescribeSubnets",
      "ec2:DescribeSecurityGroups",
      "ec2:DescribeNetworkInterfaces",
      "ec2:DescribeAvailabilityZones",
      "ec2:DescribeRouteTables",
      "ec2:DescribeInternetGateways",
      "ec2:DescribeAccountAttributes",
      "ec2:CreateNetworkInterface",
      "ec2:DeleteNetworkInterface",
      "ec2:AttachNetworkInterface",
      "ec2:DetachNetworkInterface",
      "ec2:ModifyNetworkInterfaceAttribute",
      "ec2:AssociateAddress",
      "ec2:DisassociateAddress",
      "ec2:CreateSecurityGroup",
      "ec2:DeleteSecurityGroup",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:AuthorizeSecurityGroupEgress",
      "ec2:RevokeSecurityGroupIngress",
      "ec2:RevokeSecurityGroupEgress",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "ec2:DescribeTags"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "KmsForWorkspaces"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey",
      "kms:ListAliases",
      "kms:ListKeys",
      "kms:CreateGrant"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "WorkspacesServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:CreateServiceLinkedRole"
    ]
    resources = [
      "arn:aws:iam::*:role/aws-service-role/workspaces.amazonaws.com/AWSServiceRoleForAmazonWorkSpaces",
      "arn:aws:iam::*:role/aws-service-role/workspaces-web.amazonaws.com/AWSServiceRoleForAmazonWorkSpacesWeb",
      "arn:aws:iam::*:role/aws-service-role/ds.amazonaws.com/AWSServiceRoleForDirectoryService"
    ]
  }
}

# Dedicated QA access to S3 buckets and KMS keys in the target account.
resource "aws_iam_policy" "qa_s3_access_policy" {
  provider = aws.workspace
  name     = "qa_s3_access_policy"
  path     = "/"
  policy   = data.aws_iam_policy_document.qa_s3_access_policy_document.json
}

data "aws_iam_policy_document" "qa_s3_access_policy_document" {
  statement {
    sid    = "AllowQAS3BucketAccess"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:ListBucketVersions",
      "s3:GetBucketOwnershipControls"
    ]
    resources = ["arn:aws:s3:::*"]

    condition {
      test     = "StringEquals"
      variable = "s3:ResourceAccount"
      values   = [local.environment_management.account_ids[terraform.workspace]]
    }
  }

  statement {
    sid    = "AllowQAS3ObjectAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:GetObjectTagging",
      "s3:PutObjectTagging"
    ]
    resources = ["arn:aws:s3:::*/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:ResourceAccount"
      values   = [local.environment_management.account_ids[terraform.workspace]]
    }
  }

  statement {
    sid    = "AllowQAS3KmsAccess"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = ["arn:aws:kms:*:${local.environment_management.account_ids[terraform.workspace]}:key/*"]
  }

  statement {
    #checkov:skip=CKV_AWS_111 ListAliases only supports a wildcard
    #checkov:skip=CKV_AWS_356 ListAliases only supports a wildcard
    sid       = "AllowQAListKmsAliases"
    effect    = "Allow"
    actions   = ["kms:ListAliases"]
    resources = ["*"]
  }
}
