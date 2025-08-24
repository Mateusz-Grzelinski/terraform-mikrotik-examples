module "vpc_cloud_native_A" {
  source = "../../basic-vpc"

  cidr     = "10.10.0.0/16"
  vpc_name = "cloudNativeA"
}

module "vpc_cloud_native_B" {
  source   = "../../basic-vpc"
  cidr     = "10.0.0.0/16"
  vpc_name = "vpc_cloud_native_B"
}

module "ssh" {
  source = "../../ssh-key-pair"
}

module "router_in_vpc_cloud_native_A" {
  source = "../../router-instance"

  ssh-key-pair              = module.ssh.key-pair
  subnet                    = module.vpc_cloud_native_A.subnet_pub
  vpc-id                    = module.vpc_cloud_native_A.vpc.id
  ssh_private_key_file_path = module.ssh.private_key_filename
  ssh_public_key            = trimspace(module.ssh.public_key_contents)
}

module "router_in_vpc_cloud_native_B" {
  source = "../../router-instance"

  ssh-key-pair              = module.ssh.key-pair
  subnet                    = module.vpc_cloud_native_B.subnet_pub
  vpc-id                    = module.vpc_cloud_native_B.vpc.id
  ssh_private_key_file_path = module.ssh.private_key_filename
  ssh_public_key            = trimspace(module.ssh.public_key_contents)
}

resource "aws_route" "A-to-B" {
  route_table_id         = module.vpc_cloud_native_A.rt.id
  destination_cidr_block = module.vpc_cloud_native_B.vpc.cidr_block
  network_interface_id   = module.router_in_vpc_cloud_native_A.instance.primary_network_interface_id

  depends_on = [module.router_in_vpc_cloud_native_A.instance]
}

resource "aws_route" "B-to-A" {
  route_table_id         = module.vpc_cloud_native_B.rt.id
  destination_cidr_block = module.vpc_cloud_native_A.vpc.cidr_block
  network_interface_id   = module.router_in_vpc_cloud_native_B.instance.primary_network_interface_id

  depends_on = [module.router_in_vpc_cloud_native_B.instance]
}

resource "time_sleep" "wait_after_bootstrap" {
  depends_on = [ module.router_in_vpc_cloud_native_A, module.router_in_vpc_cloud_native_B]

  create_duration = "20s"
}


resource "random_password" "ipsec_secret" {
  length  = 128
  special = false
}

locals {
  ssh_command_router_A = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PasswordAuthentication=no -i ${module.ssh.private_key_filename} ${module.router_in_vpc_cloud_native_A.mikrotik_admin_username}@${module.router_in_vpc_cloud_native_A.elastic_ip.public_ip}"
  ssh_command_router_B = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PasswordAuthentication=no -i ${module.ssh.private_key_filename} ${module.router_in_vpc_cloud_native_B.mikrotik_admin_username}@${module.router_in_vpc_cloud_native_B.elastic_ip.public_ip}"
}

# this will be cmd /C or bash
resource "null_resource" "this_A" {
  provisioner "local-exec" {
    command = "${local.ssh_command_router_A} < ${local_file.router_A_config.filename}"
  }
  depends_on = [ time_sleep.wait_after_bootstrap ]
  # depends_on = [var.router_instance]
}

data "template_file" "router_A_config" {
  template = file("${path.module}/ipsec.template.rsc")
  vars = {
    peer_public_ip = module.router_in_vpc_cloud_native_B.elastic_ip.public_ip
    peer_secret    = random_password.ipsec_secret.result
    local_cidr     = module.vpc_cloud_native_A.vpc.cidr_block
    remote_cidr    = module.vpc_cloud_native_B.vpc.cidr_block
  }
}

resource "local_file" "router_A_config" {
  content  = data.template_file.router_A_config.rendered
  filename = "${path.module}/ipsec.rendered-${module.router_in_vpc_cloud_native_A.elastic_ip.public_ip}.rsc"
}

# this will be cmd /C or bash
resource "null_resource" "this_B" {
  provisioner "local-exec" {
    command = "${local.ssh_command_router_B} < ${local_file.router_A_config.filename}"
  }
  depends_on = [ time_sleep.wait_after_bootstrap ]
  # depends_on = [var.router_instance]
}

data "template_file" "router_B_config" {
  template = file("${path.module}/ipsec.template.rsc")
  vars = {
    peer_public_ip = module.router_in_vpc_cloud_native_A.elastic_ip.public_ip
    peer_secret    = random_password.ipsec_secret.result
    local_cidr     = module.vpc_cloud_native_B.vpc.cidr_block
    remote_cidr    = module.vpc_cloud_native_A.vpc.cidr_block
  }
}

resource "local_file" "router_B_config" {
  content  = data.template_file.router_B_config.rendered
  filename = "${path.module}/ipsec.rendered-${module.router_in_vpc_cloud_native_B.elastic_ip.public_ip}.rsc"

}

