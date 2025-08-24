output "key-pair" {
  value = aws_key_pair.this
}
output "private_key_filename" {
  value = local_file.key.filename
}

output "public_key_contents" {
  value = tls_private_key.this.public_key_openssh
}