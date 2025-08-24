resource "aws_instance" "ubuntu_instance" {
  depends_on                  = [aws_internet_gateway.gw]
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = "t3.micro"
  associate_public_ip_address = true
  subnet_id                   = aws_subnet.public-mikrotik.id
  key_name                    = aws_key_pair.mikrotik-ssh-key.id
  security_groups             = [aws_security_group.yolo-sg.id]
}

resource "aws_security_group" "yolo-sg" {
  name        = "mikrotik-sg"
  description = "SG for web servers"
  vpc_id      = aws_vpc.mikrotik_vpc.id
}

resource "aws_vpc_security_group_egress_rule" "eg_allow_all" {
  security_group_id = aws_security_group.yolo-sg.id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "in_allow_all" {
  security_group_id = aws_security_group.yolo-sg.id
  description       = "Allow all inbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}



