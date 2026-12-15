# List your CircleCI project UUIDs here
variable "circleci_projects" {
  type = list(string)
  default = [
    "de1a24bf-86ce-46b6-be7c-9e3ff18c426d",
    "a8261e54-d33e-457d-987d-a7e72b8fa71d",
    "fc34a59d-eef0-41b5-95aa-49b79c9df464",
    "b7521033-fef1-4704-b6bf-a5de64dfd172",
    "e005cebb-d1a6-48b7-899f-f4e98f69b5f9",
    "8efea430-97f8-460d-8176-32cdf8cb1496",
    "9e49c173-8b12-4a45-b6f5-c070326f70e3",
    "12265069-d7d2-4793-9208-6c2776768e79",
    "4558740e-b873-4afe-ab89-c0bfac5eb1dd",
    "eae023cd-eee1-4ed6-b56c-8e13e669c11e",
    "e0dc8cbb-56a5-4d6b-a2e5-07eedc3fafbf",
    "76e04379-39d8-4324-ad9a-3a3a6fe57714",
    "0395c2c2-47ba-4f35-a1d5-14d44e44ab2f",
    "9ac0841a-b64e-4bcf-85de-5db560c160c5",
    "5bdf3d6a-7e24-430d-9421-b2d622562e67",
    "659d5a35-b178-409b-ad93-fa6c06b3cc17",
    "e470ab22-fab7-4a5e-a517-626e5caa6083",
    "5fed69c2-94a7-4928-89e0-90c61a701112",
    "be550f96-5baa-4106-9bd2-df7cadd8e2c1",
    "5bd0fe14-af38-4aa1-bbd7-8b72ba80abbf",
    "eb20746e-4f04-40bc-b874-68fde01bda11",
    "d0d6f90e-9f96-4477-a192-8986a852bb26",
    "266309bc-91c3-4cf8-9656-9774e7aca0fd",
    "92ef16a0-e54e-4edd-9e54-b21e0e3ea2c3",
    "b67f0d73-43d8-4213-9a40-dc096ee986d6",
    "190904ca-0fed-4fda-82ff-4e2a001b6882",
    "453e00f9-f8f6-444b-bc12-c0a158caa4cb",
    "53ee4338-4063-4d6c-8bb5-6ea9e6d9d1cb",
    "59ba8e7e-1d02-4a0a-a754-67888950d9cd"
  ]
}

# Build the list of allowed sub claims for CircleCI OIDC
locals {
  allowed_circleci_projects = [
    for project_id in var.circleci_projects :
    "org/${local.secret_json.organisation_id}/project/${project_id}/user/*"
  ]
}
# Shared IAM role for all CircleCI projects listed in variable `circleci_projects`.
# The trust policy is scoped to only allow these projects to assume this role via OIDC.
resource "aws_iam_role" "circleci_iam_role" {
  name                 = "circleci_iam_role"
  max_session_duration = 7200

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action = "sts:AssumeRoleWithWebIdentity",
      Effect = "Allow",
      Principal = {
        Federated = aws_iam_openid_connect_provider.circleci_oidc_provider.arn
      },
      Condition = {
        StringLike = {
          "${aws_iam_openid_connect_provider.circleci_oidc_provider.url}:sub" : local.allowed_circleci_projects
        }
      }
    }]
  })
}


data "aws_iam_policy_document" "circleci_iam_policy" {
  #checkov:skip=CKV_AWS_356:
  #checkov:skip=CKV_AWS_108: 
  #checkov:skip=CKV_AWS_109:
  #checkov:skip=CKV_AWS_110: 
  #checkov:skip=CKV_AWS_111
  statement {
    actions = [
      "athena:ListTagsForResource",
      "athena:StartQueryExecution",
      "athena:GetQueryExecution",
      "athena:CreateDataCatalog",
      "athena:DeleteDataCatalog",
      "athena:GetDataCatalog",
      "athena:GetDatabase",
      "athena:GetTableMetadata",
      "athena:ListDatabases",
      "athena:ListTableMetadata",
      "athena:UpdateDataCatalog",
      "autoscaling:PutScheduledUpdateGroupAction",
      "autoscaling:SetDesiredCapacity",
      "backup:Start*",
      "codebuild:Start*",
      "codebuild:StartBuild",
      "codebuild:BatchGetBuilds",
      "codepipeline:StartPipelineExecution",
      "dms:StartReplicationTask",
      "dms:StopReplicationTask",
      "dms:TestConnection",
      "dms:StartReplicationTaskAssessment",
      "dms:StartReplicationTaskAssessmentRun",
      "dms:DescribeEndpoints",
      "dms:DescribeEndpointSettings",
      "dms:RebootReplicationInstance",
      "dms:AddTagsToResource",
      "dms:CreateReplicationSubnetGroup",
      "dms:DeleteReplicationSubnetGroup",
      "dms:CreateReplicationInstance",
      "dms:DeleteReplicationInstance",
      "dms:CreateReplicationTask",
      "dms:DeleteReplicationTask",
      "dms:DescribeConnections",
      "dms:DescribeEndpoints",
      "dms:DescribeReplicationInstances",
      "dms:DescribeReplicationTasks",
      "dms:ModifyEndpoint",
      "dms:RemoveTagsFromResource",
      "dms:ModifyReplicationInstance",
      "dms:TestConnection",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "datasync:Create*",
      "datasync:Delete*",
      "datasync:Describe*",
      "datasync:List*",
      "datasync:TagResource",
      "datasync:StartTaskExecution",
      "ecs:RegisterTaskDefinition",
      "ecs:UpdateService",
      "ecs:deregisterTaskDefinition",
      "ecs:DescribeServices",
      "ecs:DescribeTaskDefinition",
      "ecs:*Tasks",
      "ecs:ListServices",
      "ecs:CreateService",
      "ecs:*Task",
      "ecs:ListTaskDefinitions",
      "ecs:*TaskSet",
      "ecs:TagResource",
      "ecr:DescribeImages",
      "ecr:DescribeRepositories",
      "ecr:ListImages",
      "ecr:ListTagsForResource",
      "ecr:GetAuthorizationToken",
      "ecr:GetDownloadUrlForLayer",
      "ecr:BatchGetImage",
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:UploadLayerPart",
      "ec2:DescribeInstances",
      "ec2:RunInstances",
      "ec2:CreateNetworkInterface",
      "ec2:CreateNetworkInterfacePermission",
      "ec2:AttachNetworkInterface",
      "ec2:DeleteNetworkInterface",
      "ec2:Describe*",
      "ec2:ModifyNetworkInterfaceAttribute",
      "ec2:TerminateInstances",
      "ec2:CreateTags",
      "ec2:CreateSecurityGroup",
      "ec2:DeleteSecurityGroup",
      "ec2:CreateTags",
      "ec2:DeleteTags",
      "ecr:CreateRepository",
      "elasticfilesystem:Describe*",
      "elasticfilesystem:Create*",
      "elasticfilesystem:Delete*",
      "elasticfilesystem:restore",
      "glue:GetJobRuns",
      "glue:StartJobRun",
      "glue:GetJobs",
      "glue:GetJob",
      "glue:GetTable",
      "glue:BatchGetJobs",
      "glue:ListJobs",
      "glue:StartJobRun",
      "glue:StartTrigger",
      "glue:StopSession",
      "glue:StopTrigger",
      "glue:BatchStopJobRun",
      "glue:StopWorkflowRun",
      "glue:UpdateJob",
      "glue:TagResource",
      "glue:UntagResource",
      "glue:GetSecurityConfiguration",
      "glue:GetTags",
      "glue:UpdateTrigger",
      "iam:CreatePolicyVersion",
      "iam:getRole",
      "iam:getRolePolicy",
      "iam:listAttachedRolePolicies",
      "iam:listInstanceProfilesForRole",
      "iam:listRolePolicies",
      "iam:ListRoles",
      "iam:PassRole",
      "iam:ListPolicyVersions",
      "iam:DetachRolePolicy",
      "iam:UpdateRole",
      "kinesis:PutRecord",
      "kms:DescribeKey",
      "kms:Decrypt*",
      "kms:GenerateDataKey",
      "logs:CreateLogGroup",
      "logs:DescribeLogGroups",
      "logs:DescribeResourcePolicies",
      "logs:Get*",
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "logs:List*",
      "logs:DescribeMetricFilters",
      "logs:PutMetricFilter",
      "logs:DeleteMetricFilter",
      "lambda:*",
      "s3:GetBucketLocation",
      "s3:ListBucket",
      "s3:ListAllMyBuckets",
      "s3:*BucketNotification",
      "s3:*Object*",
      "rds:*",
      "secretsmanager:ListSecrets",
      "secretsmanager:DescribeSecret",
      "secretsmanager:GetResourcePolicy",
      "ssm:GetParameter",
      "ssm:PutParameter",
      "ssm:DescribeSessions",
      "ssm:ResumeSession",
      "ssm:StartSession",
      "ssm:TerminateSession",
      "ec2:DescribeVpcs",
      "secretsmanager:GetSecretValue",
      "iam:GetPolicy",
      "dms:List*",
      "iam:GetPolicyVersion",
      "iam:DeletePolicyVersion",
      "dms:DescribeReplicationSubnetGroups",
      "dms:DescribeReplicationInstances",
      "dms:ModifyReplicationInstance",
      "dms:DescribeReplicationTasks",
      "dms:ModifyReplicationTask",
      "dms:DeleteReplicationTask",
      "dms:MoveReplicationTask",
      "dms:ModifyReplicationSubnetGroup",
      "logs:ListTagsLogGroup",
      "events:DescribeRule",
      "states:DescribeStateMachine",
      "events:ListTagsForResource",
      "states:ListStateMachineVersions",
      "events:ListTargetsByRule",
      "states:ListTagsForResource",
      "states:ValidateStateMachineDefinition",
      "iam:CreateRole",
      "iam:CreatePolicy",
      "iam:DeleteRole",
      "iam:DeletePolicy",
      "iam:PutRolePolicy",
      "iam:GetRole",
      "iam:ListRolePolicies",
      "iam:ListRoles",
      "iam:GetPolicyVersion",
      "iam:AttachRolePolicy",
      "dms:CreateEndpoint",
      "dms:DeleteEndpoint",
      "states:StopExecution",
      "states:StartExecution",
      "states:Send*",
      "states:List*",
      "states:Get*",
      "states:Describe",
      "states:CreateActivity",
      "states:DeleteActivity",
      "states:CreateStateMachine",
      "states:DeleteStateMachine",
      "states:UpdateStateMachine",
      "events:PutRule",
      "events:EnableRule",
      "events:DeleteRule",
      "events:PutTargets",
      "events:PutEvents",
      "events:RemoveTargets",
      "events:Describe*",
      "events:List*",
      "events:EnableRule",
      "events:DisableRule",
      "ec2:RevokeSecurityGroupEgress",
      "ec2:AuthorizeSecurityGroupIngress",
      "ec2:AuthorizeSecurityGroupEgress",
      "ec2:TerminateInstances",
      "ec2:RunInstances",
      "iam:AttachRolePolicy",
      "iam:DeleteRolePolicy",
      "states:TagResource",
      "states:UntagResource",
      "states:StartSyncExecution",
      "logs:PutRetentionPolicy",
      "logs:DeleteRetentionPolicy",
      "logs:CreateLogGroup",
      "logs:DeleteLogGroup",
      "logs:TagLogGroup",
      "logs:TagResource",
      "logs:UntagResource",
      "glue:CreateSecurityConfiguration",
      "glue:DeleteSecurityConfiguration",
      "glue:CreateUserDefinedFunction",
      "glue:DeleteUserDefinedFunction",
      "glue:CreateJob",
      "glue:CreateConnection",
      "glue:CreateRegistry",
      "glue:CreateSchema",
      "glue:CreateTable",
      "glue:GetTrigger",
      "glue:CreateTrigger",
      "glue:DeleteConnection",
      "glue:DeleteJob",
      "glue:DeleteRegistry",
      "glue:DeleteSchema",
      "glue:DeleteTable",
      "glue:DeleteTrigger",
      "glue:GetConnection",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:TagPolicy",
      "iam:UntagPolicy",
      "scheduler:CreateSchedule",
      "scheduler:DeleteSchedule",
      "scheduler:UpdateSchedule",
      "scheduler:TagSchedule",
      "scheduler:UntagSchedule",
      "scheduler:GetSchedule",
      "scheduler:ListSchedules",
      "scheduler:TagResource",
      "scheduler:UntagResource",
      "cloudwatch:DeleteAlarms",
      "cloudwatch:PutMetricAlarm",
      "cloudwatch:DescribeAlarms",
      "cloudwatch:PutMetricAlarm",
      "cloudwatch:DeleteAlarms",
      "cloudwatch:ListTagsForResource",
      "cloudwatch:TagResource",
      "cloudwatch:UntagResource",
      "lakeformation:RevokePermissions"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "circleci_iam_policy" {
  name        = "circleci_iam_policy"
  description = "Policy for CircleCI and GitHub Actions backend CI"
  policy      = data.aws_iam_policy_document.circleci_iam_policy.json
}

# -----------------------------------------------------------------------------
# GitHub Actions OIDC role (hmpps-reporting-workflows backend CI)
# Same permissions as circleci_iam_role; separate trust for GitHub OIDC.
# Provider already exists in member accounts via bootstrap github-actions-plan.
# Consumers: configure-aws-oidc (default role-name github_actions_iam_role).
# -----------------------------------------------------------------------------

locals {
  github_actions_backend_repos = [
    "repo:ministryofjustice/digital-prison-reporting-jobs:*",
    "repo:ministryofjustice/digital-prison-reporting-lambdas:*",
    "repo:ministryofjustice/digital-prison-reporting-domains:*",
    "repo:ministryofjustice/digital-prison-reporting-thirdparty-components:*",
    "repo:ministryofjustice/hmpps-datahub-deltalake-monitor-lambda:*",
    "repo:ministryofjustice/hmpps-datahub-landing-zone-processing-lambda:*",
    "repo:ministryofjustice/hmpps-dpr-multiphase-query-lambda:*",
    "repo:ministryofjustice/hmpps-dpr-multiphase-cleanup-lambda:*",
    "repo:ministryofjustice/hmpps-dpr-postgres-tickle-lambda:*",
    "repo:ministryofjustice/hmpps-reporting-releases:*",
    "repo:ministryofjustice/digital-prison-reporting-domain-builder:*",
    "repo:ministryofjustice/digital-prison-reporting-scheduled-dataset-lambda:*",
    "repo:ministryofjustice/digital-prison-reporting-transfer-component-ods:*",
    "repo:ministryofjustice/digital-prison-reporting-transfer-component-redshift:*",
    "repo:ministryofjustice/digital-prison-reporting-java-template:*",
  ]
}

data "aws_iam_openid_connect_provider" "github_actions" {
  url = "https://token.actions.githubusercontent.com"
}

data "aws_iam_policy_document" "github_actions_iam_assume" {
  # checkov:skip=CKV_AWS_358: subject limited to known ministryofjustice backend repos
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [data.aws_iam_openid_connect_provider.github_actions.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = local.github_actions_backend_repos
    }
  }
}

resource "aws_iam_role" "github_actions_iam_role" {
  name                 = "github_actions_iam_role"
  assume_role_policy   = data.aws_iam_policy_document.github_actions_iam_assume.json
  max_session_duration = 7200

  tags = merge(
    local.tags,
    {
      Name = "github_actions_iam_role"
    }
  )
}

resource "aws_iam_policy_attachment" "circleci_policy_attachment" {
  policy_arn = aws_iam_policy.circleci_iam_policy.arn
  roles = [
    aws_iam_role.circleci_iam_role.name,
    aws_iam_role.github_actions_iam_role.name,
  ]
  name = "circleci_policy_attachment"
}
