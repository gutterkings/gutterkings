# Project, region and zone come from SCW_DEFAULT_PROJECT_ID,
# SCW_DEFAULT_REGION and SCW_DEFAULT_ZONE; OVH credentials from OVH_*.
provider "scaleway" {}

provider "ovh" {}

# A flexible IP survives the instance, so the DNS record stays valid.
resource "scaleway_instance_ip" "game" {
  type = "routed_ipv4"
}

resource "scaleway_instance_security_group" "game" {
  name                    = "gutterkings-game"
  inbound_default_policy  = "drop"
  outbound_default_policy = "accept"
  stateful                = true

  inbound_rule {
    action   = "accept"
    protocol = "TCP"
    port     = 22
  }

  inbound_rule {
    action   = "accept"
    protocol = "TCP"
    port     = 80
  }

  inbound_rule {
    action   = "accept"
    protocol = "TCP"
    port     = 443
  }

  # HTTP/3 (QUIC), served by FrankenPHP.
  inbound_rule {
    action   = "accept"
    protocol = "UDP"
    port     = 443
  }
}

resource "scaleway_instance_server" "game" {
  name              = "gutterkings-game"
  type              = "DEV1-S"
  image             = "ubuntu_resolute"
  ip_id             = scaleway_instance_ip.game.id
  security_group_id = scaleway_instance_security_group.game.id
  state             = var.server_state

  root_volume {
    volume_type = "l_ssd"
    size_in_gb  = 20
  }

  user_data = {
    cloud-init = templatefile("${path.module}/cloud-init.yaml", {
      admin_ssh_public_key = trimspace(file("${path.module}/ssh/admin.pub"))
      ci_ssh_public_key    = trimspace(file("${path.module}/ssh/ci.pub"))
    })
  }
}

# The zone came with an A record to the OVHcloud parking page: take it over
# instead of adding a second A record next to it.
import {
  to = ovh_domain_zone_record.apex
  id = "5450838632.gutterkings.dev"
}

resource "ovh_domain_zone_record" "apex" {
  zone      = var.domain
  subdomain = ""
  fieldtype = "A"
  ttl       = 300
  target    = scaleway_instance_ip.game.address
}

# Public: the image holds only the AGPL code, never secrets, and the server
# pulls it without registry credentials.
resource "scaleway_registry_namespace" "app" {
  name        = "gutterkings"
  description = "Gutter Kings container images"
  is_public   = true
}
