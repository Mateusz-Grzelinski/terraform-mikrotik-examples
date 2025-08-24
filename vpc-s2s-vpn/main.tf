
resource "aws_vpn_gateway" "this" {
  vpc_id = var.vpc_id
}

resource "aws_customer_gateway" "this" {
  bgp_asn    = 65000
  ip_address = var.site_public_ip 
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

resource "aws_vpn_connection" "this" {
  customer_gateway_id     = aws_customer_gateway.this.id
  vpn_gateway_id          = aws_vpn_gateway.this.id
  // todo add local ip cidr for better security
  local_ipv4_network_cidr = "0.0.0.0/0"
  type                    = "ipsec.1"

  lifecycle {
    create_before_destroy = true
    # todo: it is destroyed way too oftern
    ignore_changes = all
  }


#   depends_on = [aws_customer_gateway.this]
}
