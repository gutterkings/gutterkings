terraform {
  required_version = "~> 1.13"

  required_providers {
    scaleway = {
      source  = "scaleway/scaleway"
      version = "~> 2.95"
    }
    ovh = {
      source  = "ovh/ovh"
      version = "~> 2.27"
    }
  }

  # State lives in a Scaleway bucket created by hand (see ADR 0004): OpenTofu
  # cannot create the bucket that holds its own state. Credentials come from
  # AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY (the Scaleway API key).
  backend "s3" {
    bucket = "gutterkings-tofu-state"
    key    = "gutterkings.tfstate"
    region = "fr-par"
    endpoints = {
      s3 = "https://s3.fr-par.scw.cloud"
    }
    use_lockfile = true

    # Scaleway is S3-compatible, not AWS: skip the AWS-only checks.
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_s3_checksum            = true
  }

  # Client-side encryption: the bucket only ever stores ciphertext.
  encryption {
    key_provider "pbkdf2" "passphrase" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "passphrase" {
      keys = key_provider.pbkdf2.passphrase
    }

    state {
      method   = method.aes_gcm.passphrase
      enforced = true
    }

    plan {
      method   = method.aes_gcm.passphrase
      enforced = true
    }
  }
}
