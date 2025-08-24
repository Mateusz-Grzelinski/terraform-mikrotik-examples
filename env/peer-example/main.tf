
module "vpc_cloud_peer_A" {
  source   = "../../basic-vpc"
  cidr     = "10.30.0.0/16"
  vpc_name = "peerA"
}

module "vpc_cloud_peer_B" {
  source   = "../../basic-vpc"
  cidr     = "10.40.0.0/16"
  vpc_name = "peerB"
}

resource "aws_vpc_peering_connection" "peer" {
  vpc_id      = module.vpc_cloud_peer_A.vpc.id
  peer_vpc_id = module.vpc_cloud_peer_B.vpc.id
  auto_accept = true

  tags = {
    Name = "VPC-A-to-VPC-B"
  }
}

resource "aws_route" "A-to-B" {
  route_table_id         = module.vpc_cloud_peer_A.rt.id
  destination_cidr_block = module.vpc_cloud_peer_B.vpc.cidr_block

  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

resource "aws_route" "B-to-A" {
  route_table_id         = module.vpc_cloud_peer_B.rt.id
  destination_cidr_block = module.vpc_cloud_peer_A.vpc.cidr_block

  vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
}

module "ubuntu_instance_A" {
  source = "../../ubuntu-instance"
  vpc    = module.vpc_cloud_peer_A.vpc
  subnet = module.vpc_cloud_peer_A.subnet_pub
}
module "ubuntu_instance_B" {
  source = "../../ubuntu-instance"
  vpc    = module.vpc_cloud_peer_B.vpc
  subnet = module.vpc_cloud_peer_B.subnet_pub
}

resource "aws_ec2_network_insights_path" "path" {
  source         = module.ubuntu_instance_A.instance.id
  source_ip      = module.ubuntu_instance_A.instance.private_ip
  destination    = module.ubuntu_instance_B.instance.id
  destination_ip = module.ubuntu_instance_B.instance.private_ip
  protocol       = "tcp"
}

resource "aws_ec2_network_insights_analysis" "analysis" {
  network_insights_path_id = aws_ec2_network_insights_path.path.id
}
