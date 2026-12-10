data "aws_ssm_parameter" "core_logging_bucket_arns" {
  count    = local.is-production ? 1 : 0
  provider = aws.modernisation-platform
  name     = "core_logging_bucket_arns"
}
