output "mikroitik_A_ip" {
  value = "ssh -i id_rsa -o StrictHostKeyChecking=no -o PasswordAuthentication=no ${module.router_in_vpc_cloud_native_A.mikrotik_admin_username}@${module.router_in_vpc_cloud_native_A.elastic_ip.public_ip}"

  depends_on = [ module.router_in_vpc_cloud_native_A ]
}

output "mikrotik_admin_password_A" {
  sensitive = true
  description = "To print: terraform output mikrotik_admin_password.result"
  value = nonsensitive(module.router_in_vpc_cloud_native_A.mikrotik_admin_password.result)
}

output "mikrotik_admin_password_decription" {
  value = "terraform output mikrotik_admin_password.result"
}
