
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

resource "aws_ec2_transit_gateway" "this" {
  description                     = "Example TGW for VPC Peering"
  auto_accept_shared_attachments  = "enable"
  default_route_table_association = "enable"
  default_route_table_propagation = "enable"
}

resource "aws_ec2_transit_gateway_vpc_attachment" "peerA" {
  subnet_ids         = [module.vpc_cloud_peer_A.subnet_pub.id]
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = module.vpc_cloud_peer_A.vpc.id
}

resource "aws_ec2_transit_gateway_vpc_attachment" "peerB" {
  subnet_ids         = [module.vpc_cloud_peer_B.subnet_pub.id]
  transit_gateway_id = aws_ec2_transit_gateway.this.id
  vpc_id             = module.vpc_cloud_peer_B.vpc.id
}

# Update Route Table of VPC A to point to VPC B via TGW
resource "aws_route" "route_peerA_to_peerB" {
  route_table_id         = module.vpc_cloud_peer_A.rt.id
  destination_cidr_block = module.vpc_cloud_peer_B.vpc.cidr_block
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}

# Update Route Table of VPC B to point to VPC A via TGW
resource "aws_route" "route_peerB_to_peerA" {
  route_table_id         = module.vpc_cloud_peer_B.rt.id
  destination_cidr_block = module.vpc_cloud_peer_A.vpc.cidr_block
  transit_gateway_id     = aws_ec2_transit_gateway.this.id
}


# module "vpc_cloud_peer_C" {
#   source = "../../basic-vpc"
#   cidr = "10.40.0.0/16"
#   vpc_name = "peerB"
# }

# resource "aws_route" "A-to-B" {
#   route_table_id = module.vpc_cloud_peer_A.rt.id
#   destination_cidr_block = module.vpc_cloud_peer_B.vpc.cidr_block

#   vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
# }

# resource "aws_route" "B-to-A" {
#   route_table_id = module.vpc_cloud_peer_B.rt.id
#   destination_cidr_block = module.vpc_cloud_peer_A.vpc.cidr_block

#   vpc_peering_connection_id = aws_vpc_peering_connection.peer.id
# }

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
  depends_on = [ aws_route.route_peerA_to_peerB, aws_route.route_peerB_to_peerA ]
}

resource "aws_ec2_network_insights_analysis" "analysis" {
  network_insights_path_id = aws_ec2_network_insights_path.path.id
}
