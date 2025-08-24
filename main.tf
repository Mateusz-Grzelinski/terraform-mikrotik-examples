
# resource "aws_default_vpc" "default" {
#   force_destroy = true
# }

module "ami-pipeline" {
  source = "./ami-pipeline"
}

module "vpc_cloud_native_A" {
  source = "./basic-vpc"

  cidr = "10.10.0.0/16"
  vpc_name = "cloudNativeA"
}

module "office_vpc" {
  source = "./basic-vpc"
  cidr = "10.0.0.0/16"
  vpc_name = "office_vpc"
}

module "ssh" {
  source = "./ssh-key-pair"
}

module "router_in_office" {
  source = "./router-instance"

  ami = module.ami-pipeline.mikrotik-ami.id
  ssh-key-pair = module.ssh.key-pair
  subnet = module.office_vpc.subnet_pub
  vpc-id = module.office_vpc.vpc.id
  ssh_private_key_file_path = module.ssh.private_key_filename
  ssh_public_key = trimspace(module.ssh.public_key_contents)
}

module "vpc-cloud-native-with-s2s-vpn" {
  source = "./vpc-s2s-vpn"

  vpc_id = module.vpc_cloud_native_A.vpc.id
  site_public_ip = module.router_in_office.elastic_ip.public_ip
}

module "router_ipsec_config" {
  source = "./router-config-ipsec"

  router_instance = module.router_in_office.instance
  vpn_connection = module.vpc-cloud-native-with-s2s-vpn.s2s_connection
  ssh_private_key_file_path = module.ssh.private_key_filename
  mikrotik_admin_username = module.router_in_office.mikrotik_admin_username
  local_bgp_as = module.vpc-cloud-native-with-s2s-vpn.customer_gateway.bgp_asn
  router_public_ip = module.router_in_office.elastic_ip.public_ip
}

# module "vpc-cloud-native-B" {
#   source = "./basic-vpc"
#   cidr = "10.20.0.0/16"
# }

module "ubuntu_instance_A" {
  source = "./ubuntu-instance"
  vpc    = module.vpc_cloud_native_A.vpc
  subnet = module.vpc_cloud_native_A.subnet_pub
}

resource "aws_ec2_network_insights_path" "path" {
  source         = module.ubuntu_instance_A.instance.id
  source_ip      = module.ubuntu_instance_A.instance.private_ip
  destination    = module.router_in_office.instance.id
  destination_ip = module.router_in_office.instance.private_ip
  protocol       = "tcp"
  # depends_on = [ aws_route.route_peerA_to_peerB, aws_route.route_peerB_to_peerA ]
}

