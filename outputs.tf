output "mikroitik-ip" {
  value = "ssh -i id_rsa -o StrictHostKeyChecking=no -o PasswordAuthentication=no ${module.router_in_office.mikrotik_admin_username}@${module.router_in_office.instance.public_ip}"
}

output "mikrotik_admin_password" {
  sensitive = true
  description = "To print: terraform output mikrotik_admin_password.result"
  value = nonsensitive(module.router_in_office.mikrotik_admin_password)
}

output "mikrotik_admin_password_decription" {
  value = "terraform output mikrotik_admin_password.result"
}

output "remote_tunnels_ips" {
  # sensitive = true
  value = [
    module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel1_address,
  # danger:
    nonsensitive(module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel1_preshared_key),
    module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel2_address,
  # danger:
    nonsensitive(module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel2_preshared_key),
  ]
}
