

# remove exec does not work for mikrotik
# todo failure here causes module.vpc-cloud-native-with-s2s-vpn.aws_customer_gateway.this to be recreated what takes long time
# # todo: think if remote-exec can be a part of user_data in router
# resource "null_resource" "this" {
#   connection {
#     type     = "ssh"
#     user     = "admin"
#     host     = var.router_instance.public_ip
#     private_key = file(var.ssh_private_key_file_path)
#   }

#   provisioner "remote-exec" {
#     inline = [ 
#       "/user/ssh-keys/print"
#      ]
#     # script = local_file.rendered_ipsec_script.filename
#   }
# }

locals {
  ssh_command = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PasswordAuthentication=no -i ${var.ssh_private_key_file_path} ${var.mikrotik_admin_username}@${var.router_public_ip}"
}

# this will be cmd /C or bash
resource "null_resource" "this" {
  provisioner "local-exec" {
    command = "${local.ssh_command} < ${local_file.this.filename}"
  }
  depends_on = [var.router_instance]
}

data "template_file" "ipsec" {
  template = file("${path.module}/ipsec.template.rsc")
  vars = {
    peer_public_ip_1    = var.vpn_connection.tunnel1_address
    peer_secret_1       = var.vpn_connection.tunnel1_preshared_key
    tunnel1_inside_cird = var.vpn_connection.tunnel1_inside_cidr
    # tunnel1_address            = var.vpn_connection.tunnel1_address
    tunnel1_inside_address     = var.vpn_connection.tunnel1_vgw_inside_address
    local_bgp_as               = var.local_bgp_as
    aws_tunnel1_bgp_as         = var.vpn_connection.tunnel1_bgp_asn
    local_network_to_propagate = "10.0.0.0/16"
    remote_vpc_cidr            = "10.10.0.0/16"
  }
}

resource "local_file" "this" {
  content  = data.template_file.ipsec.rendered
  filename = "${path.module}/ipsec.rendered-${var.router_public_ip}.rsc"
}

