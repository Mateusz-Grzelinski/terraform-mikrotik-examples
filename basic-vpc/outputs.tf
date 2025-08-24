output "vpc" {
  value = aws_vpc.mikrotik_vpc
}
output "rt" {
  value = aws_route_table.rt
}
output "subnet_pub" {
  value = aws_subnet.public-mikrotik
}