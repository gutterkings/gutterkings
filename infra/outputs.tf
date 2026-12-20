output "ip" {
  description = "Public IPv4 address of the game server."
  value       = scaleway_instance_ip.game.address
}

output "ssh" {
  description = "Command to log in to the game server."
  value       = "ssh -i ~/.ssh/gutterkings -o IdentitiesOnly=yes deploy@${scaleway_instance_ip.game.address}"
}
