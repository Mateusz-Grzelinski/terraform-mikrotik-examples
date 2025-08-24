output "mikroitik_A_ip" {
  value = "ssh -i id_rsa -o StrictHostKeyChecking=no -o PasswordAuthentication=no ${module.router_in_vpc_cloud_native_A.mikrotik_admin_username}@${module.router_in_vpc_cloud_native_A.elastic_ip.public_ip}"

  depends_on = [ module.router_in_vpc_cloud_native_A ]
}

output "mikrotik_admin_password_A" {
  sensitive = true
  description = "To print: terraform output mikrotik_admin_password.result"
  value = nonsensitive(module.router_in_vpc_cloud_native_A.mikrotik_admin_password.result)
}

output "mikroitik_B_ip" {
  value = "ssh -i id_rsa -o StrictHostKeyChecking=no -o PasswordAuthentication=no ${module.router_in_vpc_cloud_native_B.mikrotik_admin_username}@${module.router_in_vpc_cloud_native_B.elastic_ip.public_ip}"

  depends_on = [ module.router_in_vpc_cloud_native_B ]
}


output "mikrotik_admin_password_B" {
  sensitive = true
  description = "To print: terraform output mikrotik_admin_password.result"
  value = nonsensitive(module.router_in_vpc_cloud_native_B.mikrotik_admin_password.result)
}

output "mikrotik_admin_password_decription" {
  value = "terraform output mikrotik_admin_password.result"
}

# output "remote_tunnels_ips" {
#   # sensitive = true
#   value = [
#     module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel1_address,
#   # danger:
#     nonsensitive(module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel1_preshared_key),
#     module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel2_address,
#   # danger:
#     nonsensitive(module.vpc-cloud-native-with-s2s-vpn.s2s_connection.tunnel2_preshared_key),
#   ]
# }
