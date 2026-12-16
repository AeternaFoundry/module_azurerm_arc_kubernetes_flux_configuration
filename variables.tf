variable "arc_kubernetes_flux_configurations" {
  description = <<EOT
Map of arc_kubernetes_flux_configurations, attributes below
Required:
    - cluster_id
    - name
    - namespace
    - kustomizations (block):
        - depends_on (optional)
        - garbage_collection_enabled (optional)
        - name (required)
        - path (optional)
        - recreating_enabled (optional)
        - retry_interval_in_seconds (optional)
        - sync_interval_in_seconds (optional)
        - timeout_in_seconds (optional)
Optional:
    - continuous_reconciliation_enabled
    - scope
    - blob_storage (block):
        - account_key (optional)
        - container_id (required)
        - local_auth_reference (optional)
        - sas_token (optional)
        - service_principal (optional, block):
            - client_certificate_base64 (optional)
            - client_certificate_password (optional)
            - client_certificate_send_chain (optional)
            - client_id (required)
            - client_secret (optional)
            - tenant_id (required)
        - sync_interval_in_seconds (optional)
        - timeout_in_seconds (optional)
    - bucket (block):
        - access_key (optional)
        - bucket_name (required)
        - local_auth_reference (optional)
        - secret_key_base64 (optional)
        - sync_interval_in_seconds (optional)
        - timeout_in_seconds (optional)
        - tls_enabled (optional)
        - url (required)
    - git_repository (block):
        - https_ca_cert_base64 (optional)
        - https_key_base64 (optional)
        - https_user (optional)
        - local_auth_reference (optional)
        - reference_type (required)
        - reference_value (required)
        - ssh_known_hosts_base64 (optional)
        - ssh_private_key_base64 (optional)
        - sync_interval_in_seconds (optional)
        - timeout_in_seconds (optional)
        - url (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    cluster_id                        = string
    name                              = string
    namespace                         = string
    continuous_reconciliation_enabled = optional(bool)
    scope                             = optional(string)
    kustomizations = list(object({
      depends_on                 = optional(list(string))
      garbage_collection_enabled = optional(bool)
      name                       = string
      path                       = optional(string)
      recreating_enabled         = optional(bool)
      retry_interval_in_seconds  = optional(number)
      sync_interval_in_seconds   = optional(number)
      timeout_in_seconds         = optional(number)
    }))
    blob_storage = optional(object({
      account_key          = optional(string)
      container_id         = string
      local_auth_reference = optional(string)
      sas_token            = optional(string)
      service_principal = optional(object({
        client_certificate_base64     = optional(string)
        client_certificate_password   = optional(string)
        client_certificate_send_chain = optional(bool)
        client_id                     = string
        client_secret                 = optional(string)
        tenant_id                     = string
      }))
      sync_interval_in_seconds = optional(number)
      timeout_in_seconds       = optional(number)
    }))
    bucket = optional(object({
      access_key               = optional(string)
      bucket_name              = string
      local_auth_reference     = optional(string)
      secret_key_base64        = optional(string)
      sync_interval_in_seconds = optional(number)
      timeout_in_seconds       = optional(number)
      tls_enabled              = optional(bool)
      url                      = string
    }))
    git_repository = optional(object({
      https_ca_cert_base64     = optional(string)
      https_key_base64         = optional(string)
      https_user               = optional(string)
      local_auth_reference     = optional(string)
      reference_type           = string
      reference_value          = string
      ssh_known_hosts_base64   = optional(string)
      ssh_private_key_base64   = optional(string)
      sync_interval_in_seconds = optional(number)
      timeout_in_seconds       = optional(number)
      url                      = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        length(v.kustomizations) >= 1
      )
    ])
    error_message = "Each kustomizations list must contain at least 1 items"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        can(regex("^[a-z\\d]([-a-z\\d]{0,28}[a-z\\d])?$", v.name))
      )
    ])
    error_message = "`name` must be between 1 and 30 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        can(regex("^(/[^/]+/[^/]+)+$", v.cluster_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        alltrue([for item in v.kustomizations : (can(regex("^[a-z\\d]([-a-z\\d]{0,28}[a-z\\d])?$", item.name)))])
      )
    ])
    error_message = "`name` of `kustomizations` must be between 1 and 30 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        alltrue([for item in v.kustomizations : (item.path == null || (length(item.path) > 0))])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        alltrue([for item in v.kustomizations : (item.timeout_in_seconds == null || (item.timeout_in_seconds >= 1 && item.timeout_in_seconds <= 35791394))])
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        alltrue([for item in v.kustomizations : (item.sync_interval_in_seconds == null || (item.sync_interval_in_seconds >= 1 && item.sync_interval_in_seconds <= 35791394))])
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        alltrue([for item in v.kustomizations : (item.retry_interval_in_seconds == null || (item.retry_interval_in_seconds >= 1 && item.retry_interval_in_seconds <= 35791394))])
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        can(regex("^[a-z\\d]([-a-z\\d]{0,61}[a-z\\d])?$", v.namespace))
      )
    ])
    error_message = "`name` must be between 1 and 63 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.account_key == null || (length(v.blob_storage.account_key) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.local_auth_reference == null || (can(regex("^[a-z\\d]([-a-z\\d]{0,61}[a-z\\d])?$", v.blob_storage.local_auth_reference))))
      )
    ])
    error_message = "`local_auth_reference` must be between 1 and 63 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.sas_token == null || (length(v.blob_storage.sas_token) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.service_principal == null || (length(v.blob_storage.service_principal.client_id) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.service_principal == null || (length(v.blob_storage.service_principal.tenant_id) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.service_principal == null || (v.blob_storage.service_principal.client_certificate_base64 == null || (length(v.blob_storage.service_principal.client_certificate_base64) > 0)))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.service_principal == null || (v.blob_storage.service_principal.client_certificate_password == null || (length(v.blob_storage.service_principal.client_certificate_password) > 0)))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.service_principal == null || (v.blob_storage.service_principal.client_secret == null || (length(v.blob_storage.service_principal.client_secret) > 0)))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.sync_interval_in_seconds == null || (v.blob_storage.sync_interval_in_seconds >= 1 && v.blob_storage.sync_interval_in_seconds <= 35791394))
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.blob_storage == null || (v.blob_storage.timeout_in_seconds == null || (v.blob_storage.timeout_in_seconds >= 1 && v.blob_storage.timeout_in_seconds <= 35791394))
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (can(regex("^[a-z\\d]([-a-z\\d]{0,61}[a-z\\d])?$", v.bucket.bucket_name)))
      )
    ])
    error_message = "`bucket_name` must be between 1 and 63 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (v.bucket.access_key == null || (length(v.bucket.access_key) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (v.bucket.secret_key_base64 == null || (can(base64decode(v.bucket.secret_key_base64))))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (v.bucket.local_auth_reference == null || (can(regex("^[a-z\\d]([-a-z\\d]{0,61}[a-z\\d])?$", v.bucket.local_auth_reference))))
      )
    ])
    error_message = "`local_auth_reference` must be between 1 and 63 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (v.bucket.sync_interval_in_seconds == null || (v.bucket.sync_interval_in_seconds >= 1 && v.bucket.sync_interval_in_seconds <= 35791394))
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.bucket == null || (v.bucket.timeout_in_seconds == null || (v.bucket.timeout_in_seconds >= 1 && v.bucket.timeout_in_seconds <= 35791394))
      )
    ])
    error_message = "must be between 1 and 35791394"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (contains(["branch", "commit", "semver", "tag"], v.git_repository.reference_type))
      )
    ])
    error_message = "must be one of: \"branch\", \"commit\", \"semver\", \"tag\""
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (length(v.git_repository.reference_value) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.https_ca_cert_base64 == null || (can(base64decode(v.git_repository.https_ca_cert_base64))))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.https_user == null || (length(v.git_repository.https_user) > 0))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.https_key_base64 == null || (can(base64decode(v.git_repository.https_key_base64))))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.local_auth_reference == null || (can(regex("^[a-z\\d]([-a-z\\d]{0,61}[a-z\\d])?$", v.git_repository.local_auth_reference))))
      )
    ])
    error_message = "`local_auth_reference` must be between 1 and 63 characters. It can contain only lowercase letters, numbers, and hyphens (-). It must start and end with a lowercase letter or number."
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.ssh_private_key_base64 == null || (can(base64decode(v.git_repository.ssh_private_key_base64))))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.git_repository == null || (v.git_repository.ssh_known_hosts_base64 == null || (can(base64decode(v.git_repository.ssh_known_hosts_base64))))
      )
    ])
    error_message = "must be valid base64"
  }
  validation {
    condition = alltrue([
      for k, v in var.arc_kubernetes_flux_configurations : (
        v.scope == null || (contains(["cluster", "namespace"], v.scope))
      )
    ])
    error_message = "must be one of: \"cluster\", \"namespace\""
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

