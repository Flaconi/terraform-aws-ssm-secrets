variable "tags" {
  description = "Tags applied to the resources"
  type        = map(string)
  default     = {}
}

variable "kms_alias" {
  description = "kms_alias sets the kms alias used for SecureString"
  type        = string
  default     = "alias/aws/ssm"
}

variable "name_prefix" {
  description = "name_prefix prefixes the given name with a prefix"
  type        = string
  default     = ""
}

variable "parameters" {
  description = "A list of dicts with parameter information"
  type = list(object({
    name  = string
    type  = optional(string, "SecureString") # String, StringList or SecureString
    value = string
    tier  = optional(string, "Standard") # Standard, Advanced or Intelligent-Tiering
  }))
  default = []
}

variable "secret_parameters_wo" {
  description = "Additional keys of the Secrets Manager secret that must not reach the Terraform state or plan, e.g. private keys. Name to value. They are not created as SSM parameters. Needs `secret_parameters_wo_version`"
  type        = map(string)
  default     = {}
  nullable    = false
  ephemeral   = true

  validation {
    condition     = (length(var.secret_parameters_wo) > 0) == (var.secret_parameters_wo_version != null)
    error_message = "Set secret_parameters_wo and secret_parameters_wo_version together."
  }

  validation {
    condition     = length(setintersection(keys(var.secret_parameters_wo), [for parameter in var.parameters : parameter.name])) == 0
    error_message = "A name must not be in both parameters and secret_parameters_wo."
  }
}

variable "secret_parameters_wo_version" {
  description = "Version of `secret_parameters_wo`. Increase it when one of these values changes, Terraform cannot detect that itself"
  type        = number
  default     = null
}
