variable "state_passphrase" {
  description = "Passphrase that encrypts the state and plan files (TF_VAR_state_passphrase)."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.state_passphrase) >= 16
    error_message = "The state passphrase must be at least 16 characters long."
  }
}

variable "domain" {
  description = "DNS zone at OVHcloud that serves the game."
  type        = string
  default     = "gutterkings.dev"
}
