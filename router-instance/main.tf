locals {
  ssh_command             = "ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PasswordAuthentication=no -i ${var.ssh_private_key_file_path} admin@${aws_eip.this.public_ip}"
  mikrotik_admin_username = "aws-admin"
}

data "aws_ami" "mikrotik" {
  most_recent = true

  filter {
    name   = "tag:Name"
    values = ["mikrotik-ami"]
  }

  owners = ["self"]  # Only your account's AMIs
}


resource "random_password" "mikrotik_admin_password" {
  length  = 16
  special = false
}

resource "null_resource" "always_run" { triggers = { timestamp = "${timestamp()}" } }

resource "aws_instance" "this" {
  ami                         = coalesce(var.ami, data.aws_ami.mikrotik.id)
  instance_type               = "t2.micro"
  associate_public_ip_address = true
  enable_primary_ipv6         = false
  ebs_optimized               = true
  subnet_id                   = var.subnet.id
  key_name                    = var.ssh-key-pair.key_name
  vpc_security_group_ids      = [aws_security_group.this.id]
  # todo error repoting from user_data does not exist
  # todo user_data is usually not executed
  # user_data = data.template_file.bootstrap.rendered
  #   <<-EOF
  #     /file/add name="test" 
  #     EOF
  lifecycle {
    # oh well... it is easy to nuke router with improper config, but not so easy to replace it
    replace_triggered_by = [null_resource.always_run]
  }

  
  provisioner "local-exec" { 
    interpreter = [ "bash", "-c" ] # windows wsl workaround
    command = "sleep 15" 
    # too long...
    # command = "aws ec2 wait instance-status-ok --instances ${self.id}" 
  }
  tags = {
    Name = "Mikrotik router"
  }
}

resource "aws_eip" "this" {
  instance = aws_instance.this.id
  domain = "vpc"
  # depends_on = [aws_instance.this]
}

# todo not neede?
resource "aws_eip_association" "this" {
  instance_id   = aws_instance.this.id
  allocation_id = aws_eip.this.id
}

# todo: this can fail silently
resource "null_resource" "this" {
  provisioner "local-exec" {
    #     command = <<EOT
    # ${local.ssh_command} <<EOF
    # ${data.template_file.bootstrap.rendered}
    # EOF
    # EOT
    command = "${local.ssh_command} < ${local_file.this.filename}"
  }
  depends_on = [aws_instance.this]
  lifecycle {
    # todo 
    replace_triggered_by = [aws_instance.this]
  }
  # triggers = {
  #   always_run = timestamp()
  # }

}

resource "local_file" "this" {
  content  = data.template_file.bootstrap.rendered
  filename = "${path.module}/bootstrap.rendered.${aws_eip_association.this.public_ip}.rsc"
}

data "template_file" "bootstrap" {
  template = file("${path.module}/bootstrap.template.rsc")
  vars = {
    system_identity                    = "mikrotik-${var.subnet.id}"
    mikrotik_admin_username            = local.mikrotik_admin_username
    mikrotik_admin_password            = random_password.mikrotik_admin_password.result
    mikrotik_admin_public_key_contents = var.ssh_public_key
  }
}

resource "aws_security_group" "this" {
  name        = "mikrotik-sg"
  description = "SG for web servers"
  vpc_id      = var.vpc-id
}

resource "aws_vpc_security_group_egress_rule" "eg_allow_all" {
  security_group_id = aws_security_group.this.id
  description       = "Allow all outbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "in_allow_all" {
  security_group_id = aws_security_group.this.id
  description       = "Allow all inbound traffic"
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
