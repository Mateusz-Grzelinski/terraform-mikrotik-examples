# output "ubuntu-ip" {
#   value = "ssh -i id_rsa ubuntu@${aws_instance.ubuntu_instance.public_ip}"
# }

# output "mikrotik-ip" {
#   value = "ssh admin@${aws_instance.mikrotik_instance.public_ip}"
# }

# output "local-ip" {
#   value = tomap({
#     for name, vm in azurerm_network_interface.main : name => vm.private_ip_address
#   })
# }

output "my-remote-ip" {
  value = trimspace(data.http.my-ip.response_body)
}

output "remote-tunnels-ips" {
  # sensitive = true
  value = [
    aws_vpn_connection.s2s-vpn.tunnel1_address,
  # danger:
    nonsensitive(aws_vpn_connection.s2s-vpn.tunnel1_preshared_key),
    aws_vpn_connection.s2s-vpn.tunnel2_address,
  # danger:
    nonsensitive(aws_vpn_connection.s2s-vpn.tunnel2_preshared_key),
  ]
}
