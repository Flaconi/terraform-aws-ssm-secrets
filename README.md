# terraform-aws-ssm-secrets

Wrapper to store ssm parameters and also the same values as a secret in secrets manager.

<!-- Uncomment and replace with your module name
[![lint](https://github.com/flaconi/terraform-aws-ssm-secrets/workflows/lint/badge.svg)](https://github.com/flaconi/terraform-aws-ssm-secrets/actions?query=workflow%3Alint)
[![test](https://github.com/flaconi/terraform-aws-ssm-secrets/workflows/test/badge.svg)](https://github.com/flaconi/terraform-aws-ssm-secrets/actions?query=workflow%3Atest)
[![Tag](https://img.shields.io/github/tag/flaconi/terraform-aws-ssm-secrets.svg)](https://github.com/flaconi/terraform-aws-ssm-secrets/releases)
-->
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

For requirements regarding module structure: [style-guide-terraform.md](https://github.com/Flaconi/devops-docs/blob/master/doc/conventions/style-guide-terraform.md)

## Values that must not reach the Terraform state

`parameters` are stored in the Terraform state. Use `secret_parameters_wo` for values that must not be, such as private
keys. They are added to the same Secrets Manager secret, but not created as SSM parameters.

```hcl
module "ssm_secrets" {
  source = "github.com/Flaconi/terraform-aws-ssm-secrets?ref=<version>"

  name_prefix = "/example/"
  parameters  = [{ name = "sqs_arn", value = "arn:aws:sqs:eu-central-1:123456789012:example", type = "String" }]

  secret_parameters_wo         = { client_key = var.client_key } # var.client_key must be ephemeral
  secret_parameters_wo_version = 1
}
```

- Increase `secret_parameters_wo_version` when one of the write-only values changes. Terraform cannot detect that itself.
- A change of `parameters` also writes the secret again, including the write-only values.
- Terraform overwrites the whole secret. Keys that were added by hand are lost on the next write.
- Before removing both inputs, make sure that nothing uses these keys any more: the next apply removes them.

<!-- TFDOCS_HEADER_START -->


<!-- TFDOCS_HEADER_END -->

<!-- TFDOCS_PROVIDER_START -->
## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | ~> 6.0 |

<!-- TFDOCS_PROVIDER_END -->

<!-- TFDOCS_REQUIREMENTS_START -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.11 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~> 6.0 |

<!-- TFDOCS_REQUIREMENTS_END -->

<!-- TFDOCS_INPUTS_START -->
## Required Inputs

No required inputs.

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_tags"></a> [tags](#input\_tags)

Description: Tags applied to the resources

Type: `map(string)`

Default: `{}`

### <a name="input_kms_alias"></a> [kms\_alias](#input\_kms\_alias)

Description: kms\_alias sets the kms alias used for SecureString

Type: `string`

Default: `"alias/aws/ssm"`

### <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix)

Description: name\_prefix prefixes the given name with a prefix

Type: `string`

Default: `""`

### <a name="input_parameters"></a> [parameters](#input\_parameters)

Description: A list of dicts with parameter information

Type:

```hcl
list(object({
    name  = string
    type  = optional(string, "SecureString") # String, StringList or SecureString
    value = string
    tier  = optional(string, "Standard") # Standard, Advanced or Intelligent-Tiering
  }))
```

Default: `[]`

### <a name="input_secret_parameters_wo"></a> [secret\_parameters\_wo](#input\_secret\_parameters\_wo)

Description: Additional keys of the Secrets Manager secret that must not reach the Terraform state or plan, e.g. private keys. Name to value. They are not created as SSM parameters. Needs `secret_parameters_wo_version`

Type: `map(string)`

Default: `{}`

### <a name="input_secret_parameters_wo_version"></a> [secret\_parameters\_wo\_version](#input\_secret\_parameters\_wo\_version)

Description: Version of `secret_parameters_wo`. Increase it when one of these values changes, Terraform cannot detect that itself

Type: `number`

Default: `null`

<!-- TFDOCS_INPUTS_END -->

<!-- TFDOCS_OUTPUTS_START -->
## Outputs

| Name | Description |
|------|-------------|
| <a name="output_parameter_arns"></a> [parameter\_arns](#output\_parameter\_arns) | Map of parameter name and arn |

<!-- TFDOCS_OUTPUTS_END -->

## License

**[MIT License](LICENSE)**

Copyright (c) 2024 **[Flaconi GmbH](https://github.com/flaconi)**
