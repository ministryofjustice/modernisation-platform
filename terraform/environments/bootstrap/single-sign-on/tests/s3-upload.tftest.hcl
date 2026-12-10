# Run with TF_WORKSPACE=ccms-ebs-test terraform test -filter=tests/s3-upload.tftest.hcl.
mock_provider "aws" {}
mock_provider "aws" { alias = "workspace" }
mock_provider "aws" { alias = "modernisation-secrets-read" }
mock_provider "aws" { alias = "core-shared-services" }

mock_provider "aws" {
  alias = "sso-management"

  mock_data "aws_identitystore_group" {
    defaults = {
      group_id = "12345678-1234-1234-1234-123456789012"
    }
  }
}

override_data {
  target = data.aws_secretsmanager_secret_version.environment_management
  values = {
    secret_string = jsonencode({
      aws_organizations_root_account_id = "111111111111"
      account_ids = {
        ccms-ebs-test                   = "222222222222"
        core-shared-services-production = "333333333333"
      }
    })
  }
}

override_data {
  target = data.terraform_remote_state.mp-sso-permissions-sets
  values = {
    outputs = {
      ssoadmin_instances = {
        arns               = ["arn:aws:sso:::instance/ssoins-1234567890abcdef"]
        identity_store_ids = ["d-1234567890"]
      }
      s3_upload = "arn:aws:sso:::permissionSet/ssoins-1234567890abcdef/ps-1234567890abcdef"
    }
  }
}

override_data {
  target = data.aws_iam_policy_document.s3_upload_policy_document
  values = { json = "{\"Version\":\"2012-10-17\",\"Statement\":[]}" }
}

run "s3_upload_account_assignments" {
  command = plan

  plan_options {
    target = [aws_ssoadmin_account_assignment.s3_upload]
  }

  assert {
    condition = (
      toset(keys(aws_ssoadmin_account_assignment.s3_upload)) == toset([
        "laa-ccms-qat-s3-upload",
        "laa-soa-developers-s3-upload",
      ]) &&
      alltrue([for key, assignment in aws_ssoadmin_account_assignment.s3_upload :
        assignment.target_id == "222222222222" &&
        assignment.target_type == "AWS_ACCOUNT" &&
        assignment.principal_type == "GROUP" &&
        assignment.principal_id == data.aws_identitystore_group.member[trimsuffix(key, "-s3-upload")].group_id &&
        assignment.permission_set_arn == data.terraform_remote_state.mp-sso-permissions-sets.outputs.s3_upload
      ])
    )
    error_message = "Only the two s3-upload groups in ccms-ebs-test must be assigned to that account with the exported permission set."
  }
}
