output "s2s_connection" {
  value = aws_vpn_connection.this
}

output "customer_gateway" {
  value = aws_customer_gateway.this
}

# output "as" {
#   description = "bgp autonomus system number"
#   value = aws_customer_gateway.this.
# }