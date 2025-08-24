

# resource "aws_instance" "mikrotik_instance" {
#   depends_on                  = [aws_internet_gateway.gw]
#   ami                         = data.aws_ami.mikrotik.id
#   instance_type               = "t3.micro"
#   associate_public_ip_address = true
#   subnet_id                   = aws_subnet.public-mikrotik.id
#   key_name                    = aws_key_pair.mikrotik-ssh-key.id
#   security_groups             = [aws_security_group.yolo-sg.id]
# #   user_data = 
# }

