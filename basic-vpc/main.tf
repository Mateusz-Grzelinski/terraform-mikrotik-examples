
locals {
  cidr = var.cidr # "10.1.0.0/16"
}

resource "aws_vpc" "mikrotik_vpc" {
  cidr_block = local.cidr
  tags = {
    "Name": var.vpc_name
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