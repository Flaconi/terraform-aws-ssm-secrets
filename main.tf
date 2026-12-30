locals {
  values = { for parameter in var.parameters : parameter.name => parameter.value }

  # With write-only parameters the whole secret is written write-only: one JSON object cannot be half in the state.
  write_only = var.secret_parameters_wo_version != null

  # Terraform cannot see changes of a write-only value, only of its version. The version is therefore derived from the
  # other parameters too, so that a change of those still updates the secret.
  secret_string_wo_version = local.write_only ? parseint(substr(sha256(jsonencode([local.values, var.secret_parameters_wo_version])), 0, 7), 16) : null
}

data "aws_kms_key" "this" {
  count  = anytrue([for parameter in var.parameters : parameter.type == "SecureString"]) ? 1 : 0
  key_id = var.kms_alias
}

resource "aws_ssm_parameter" "this" {
  for_each = { for parameter in var.parameters : parameter.name => parameter }

  name   = "${var.name_prefix}${each.value.name}"
  type   = each.value.type
  value  = each.value.value
  tier   = each.value.tier
  key_id = each.value.type == "SecureString" ? one(data.aws_kms_key.this[*].arn) : null
  tags   = var.tags

  overwrite = true
}

module "secrets" {
  source = "github.com/terraform-aws-modules/terraform-aws-secrets-manager?ref=v2.2.0"

  create = length(var.parameters) > 0 || local.write_only

  tags = var.tags

  kms_key_id = "alias/aws/secretsmanager"

  name        = trimsuffix(var.name_prefix, "/")
  description = "Secrets for the ${var.tags.Project} application"

  secret_string            = local.write_only ? null : jsonencode(local.values)
  secret_string_wo         = local.write_only ? jsonencode(merge(local.values, var.secret_parameters_wo)) : null
  secret_string_wo_version = local.secret_string_wo_version
}
