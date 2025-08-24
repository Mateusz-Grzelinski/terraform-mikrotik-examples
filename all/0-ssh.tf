# import {
#   to = aws_key_pair.deployer
#   id = "deployer"
# }

resource "aws_key_pair" "mikrotik-ssh-key" {
    key_name   = "mikrotik-ssh"
    public_key = "${tls_private_key.t.public_key_openssh}"
}
resource "tls_private_key" "t" {
    algorithm = "RSA"
}
resource "local_file" "key" {
    content  = "${tls_private_key.t.private_key_pem}"
    filename = "id_rsa"

    # will fail on windows....
    # provisioner "local-exec" {
    #     command = "chmod 600 id_rsa"
    # }
}

resource "local_file" "key-pub" {
    content  = "${tls_private_key.t.public_key_openssh}"
    filename = "id_rsa.pub"
}