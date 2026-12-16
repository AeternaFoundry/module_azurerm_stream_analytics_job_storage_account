variable "stream_analytics_job_storage_accounts" {
  description = <<EOT
Map of stream_analytics_job_storage_accounts, attributes below
Required:
    - authentication_mode
    - storage_account_name
    - stream_analytics_job_id
Optional:
    - storage_account_key
    - storage_account_key_key_vault_id (with storage_account_key_key_vault_secret_name, reads storage_account_key from Key Vault instead)
    - storage_account_key_key_vault_secret_name (with storage_account_key_key_vault_id, reads storage_account_key from Key Vault instead)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    authentication_mode                       = string
    storage_account_name                      = string
    stream_analytics_job_id                   = string
    storage_account_key                       = optional(string)
    storage_account_key_key_vault_id          = optional(string)
    storage_account_key_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_job_storage_accounts : (
        (v.storage_account_key_key_vault_id == null) == (v.storage_account_key_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both storage_account_key_key_vault_id and storage_account_key_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_job_storage_accounts : (
        can(regex("^(/[^/]+/[^/]+)+$", v.stream_analytics_job_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_job_storage_accounts : (
        contains(["Msi", "ConnectionString"], v.authentication_mode)
      )
    ])
    error_message = "must be one of: \"Msi\", \"ConnectionString\""
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_job_storage_accounts : (
        length(v.storage_account_name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.stream_analytics_job_storage_accounts : (
        v.storage_account_key == null || (length(v.storage_account_key) > 0)
      )
    ])
    error_message = "must not be empty"
  }
}

