# Checks of the write-only secret values, with a mocked AWS provider. All values are dummies.
# Run with: terraform init && terraform test
mock_provider "aws" {}

variables {
  name_prefix = "/demo/"
  tags        = { Project = "demo" }
  parameters  = [{ name = "a", value = "one", type = "String" }]
  # An ephemeral input has to be set in both the plan and the apply of a run
  secret_parameters_wo = {}
}

run "without_write_only_values" {
  command = apply

  assert {
    condition     = local.secret_string_wo_version == null && !local.write_only
    error_message = "Without write-only values the secret must be written as before."
  }
}

run "switch_to_write_only" {
  command = apply

  variables {
    secret_parameters_wo         = { client_key = "dummy" }
    secret_parameters_wo_version = 1
  }

  assert {
    condition     = local.secret_string_wo_version == parseint(substr(sha256(jsonencode([{ a = "one" }, 1])), 0, 7), 16)
    error_message = "The secret must be written write-only."
  }

  assert {
    condition     = join(",", keys(aws_ssm_parameter.this)) == "a"
    error_message = "Write-only values must not become SSM parameters."
  }
}

run "no_change" {
  command = plan

  variables {
    secret_parameters_wo         = { client_key = "dummy" }
    secret_parameters_wo_version = 1
  }

  assert {
    condition     = local.secret_string_wo_version == parseint(substr(sha256(jsonencode([{ a = "one" }, 1])), 0, 7), 16)
    error_message = "The version must stay the same without a change."
  }
}

run "changed_parameter" {
  command = plan

  variables {
    parameters                   = [{ name = "a", value = "two", type = "String" }]
    secret_parameters_wo         = { client_key = "dummy" }
    secret_parameters_wo_version = 1
  }

  assert {
    condition     = local.secret_string_wo_version != parseint(substr(sha256(jsonencode([{ a = "one" }, 1])), 0, 7), 16)
    error_message = "A changed parameter must update the secret."
  }
}

run "rotated_value" {
  command = plan

  variables {
    secret_parameters_wo         = { client_key = "dummy-2" }
    secret_parameters_wo_version = 2
  }

  assert {
    condition     = local.secret_string_wo_version != parseint(substr(sha256(jsonencode([{ a = "one" }, 1])), 0, 7), 16)
    error_message = "A new version must update the secret."
  }
}

run "only_write_only_values" {
  command = plan

  variables {
    parameters                   = []
    secret_parameters_wo         = { client_key = "dummy" }
    secret_parameters_wo_version = 1
  }

  assert {
    condition     = local.write_only && length(aws_ssm_parameter.this) == 0
    error_message = "Write-only values must work without parameters."
  }
}

run "values_without_version" {
  command = plan

  variables {
    secret_parameters_wo = { client_key = "dummy" }
  }

  expect_failures = [var.secret_parameters_wo]
}

run "version_without_values" {
  command = plan

  variables {
    secret_parameters_wo_version = 1
  }

  expect_failures = [var.secret_parameters_wo]
}

run "name_in_both" {
  command = plan

  variables {
    secret_parameters_wo         = { a = "dummy" }
    secret_parameters_wo_version = 1
  }

  expect_failures = [var.secret_parameters_wo]
}
