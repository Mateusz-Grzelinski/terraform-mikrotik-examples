
locals {
  cidr = "10.1.0.0/16"
}
# Create a VPC
resource "aws_vpc" "mikrotik_vpc" {
  cidr_block = local.cidr
  tags = {
    Name = "my-mikrotik-vpc"
  }
}

resource "aws_internet_gateway" "gw" {}

resource "aws_internet_gateway_attachment" "gw-attach" {
  internet_gateway_id = aws_internet_gateway.gw.id
  vpc_id              = aws_vpc.mikrotik_vpc.id
}

resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.mikrotik_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }

  depends_on = [aws_internet_gateway.gw]
}

resource "aws_subnet" "public-mikrotik" {
  vpc_id = aws_vpc.mikrotik_vpc.id

  cidr_block              = cidrsubnet(local.cidr, 12, 1)
  map_public_ip_on_launch = true
}

resource "aws_route_table_association" "public-mikrotik-ass" {
  subnet_id      = aws_subnet.public-mikrotik.id
  route_table_id = aws_route_table.rt.id
}

resource "aws_vpn_gateway" "vpg" {
  vpc_id = aws_vpc.mikrotik_vpc.id
}

resource "aws_customer_gateway" "cg" {
  bgp_asn    = 65000
  ip_address = "1.2.3.4" # trimspace(data.http.my-ip.response_body)
  type       = "ipsec.1"
  tags = {
    Name = "to-mikrotik-gateway"
    # uuidForceRecreate = uuid()
  }
  lifecycle {
    prevent_destroy = false
  }

  # depends_on = [ aws_vpn_connection.s2s-vpn ]

}

resource "aws_vpn_connection" "s2s-vpn" {
  customer_gateway_id     = aws_customer_gateway.cg.id
  vpn_gateway_id          = aws_vpn_gateway.vpg.id
  local_ipv4_network_cidr = local.cidr
  type                    = "ipsec.1"

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [aws_customer_gateway.cg, aws_vpc.mikrotik_vpc]
}
