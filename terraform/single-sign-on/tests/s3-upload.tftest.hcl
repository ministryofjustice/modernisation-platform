mock_provider "aws" {}

mock_provider "aws" {
  alias           = "sso-management"
  override_during = plan

  mock_data "aws_ssoadmin_instances" {
    defaults = {
      arns               = ["arn:aws:sso:::instance/ssoins-1234567890abcdef"]
      identity_store_ids = ["d-1234567890"]
    }
  }

  mock_resource "aws_ssoadmin_permission_set" {
    defaults = {
      arn = "arn:aws:sso:::permissionSet/ssoins-1234567890abcdef/ps-1234567890abcdef"
    }
  }
}

override_data {
  target = data.aws_secretsmanager_secret_version.environment_management
  values = {
    secret_string = jsonencode({
      aws_organizations_root_account_id = "111111111111"
    })
  }
}

run "s3_upload_permission_set" {
  command = plan

  plan_options {
    target = [aws_ssoadmin_customer_managed_policy_attachment.modernisation_platform_s3_upload]
  }

  assert {
    condition = (
      aws_ssoadmin_customer_managed_policy_attachment.modernisation_platform_s3_upload.permission_set_arn == output.s3_upload &&
      aws_ssoadmin_customer_managed_policy_attachment.modernisation_platform_s3_upload.instance_arn == aws_ssoadmin_permission_set.modernisation_platform_s3_upload.instance_arn &&
      one(aws_ssoadmin_customer_managed_policy_attachment.modernisation_platform_s3_upload.customer_managed_policy_reference).name == "s3_upload_policy" &&
      one(aws_ssoadmin_customer_managed_policy_attachment.modernisation_platform_s3_upload.customer_managed_policy_reference).path == "/"
    )
    error_message = "The exported S3 upload permission set must attach the existing account-local artefact policy."
  }
}
