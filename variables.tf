variable "iothub_file_uploads" {
  description = <<EOT
Map of iothub_file_uploads, attributes below
Required:
    - connection_string (or both of the two fields below)
    - connection_string_key_vault_id (with connection_string_key_vault_secret_name, reads connection_string from Key Vault instead)
    - connection_string_key_vault_secret_name (with connection_string_key_vault_id, reads connection_string from Key Vault instead)
    - container_name
    - iothub_id
Optional:
    - authentication_type
    - default_ttl
    - identity_id
    - lock_duration
    - max_delivery_count
    - notifications_enabled
    - sas_ttl
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    connection_string                       = optional(string)
    connection_string_key_vault_id          = optional(string)
    connection_string_key_vault_secret_name = optional(string)
    container_name                          = string
    iothub_id                               = string
    authentication_type                     = optional(string)
    default_ttl                             = optional(string)
    identity_id                             = optional(string)
    lock_duration                           = optional(string)
    max_delivery_count                      = optional(number)
    notifications_enabled                   = optional(bool)
    sas_ttl                                 = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        v.connection_string != null || (v.connection_string_key_vault_id != null && v.connection_string_key_vault_secret_name != null)
      )
    ])
    error_message = "must set connection_string, or both connection_string_key_vault_id and connection_string_key_vault_secret_name"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        (v.connection_string_key_vault_id == null) == (v.connection_string_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both connection_string_key_vault_id and connection_string_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        v.connection_string == null || (length(v.connection_string) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        (can(regex("^\\$root$|^\\$web$|^[0-9a-z-]+$", v.container_name))) && (length(v.container_name) >= 3 && length(v.container_name) <= 63) && (!can(regex("^-", v.container_name)))
      )
    ])
    error_message = "all of: only lowercase alphanumeric characters and hyphens allowed; must be between 3 and 63 characters; cannot begin with a hyphen"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        v.authentication_type == null || (contains(["identityBased", "keyBased"], v.authentication_type))
      )
    ])
    error_message = "must be one of: \"identityBased\", \"keyBased\""
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        v.identity_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.identity_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.iothub_file_uploads : (
        v.max_delivery_count == null || (v.max_delivery_count >= 1 && v.max_delivery_count <= 100)
      )
    ])
    error_message = "must be between 1 and 100"
  }
  # Note: 8 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

