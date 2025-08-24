output "instance" {
    value = aws_instance.this
}

output "elastic_ip" {
    value = aws_eip.this
}

output "mikrotik_admin_password" {
  value = random_password.mikrotik_admin_password
}

output "bootstrap_result" {
    value = null_resource.this
}
output "mikrotik_admin_username" {
  value = local.mikrotik_admin_username
}