output "my_visible_ip" {
  value = trimspace(data.http.my-ip.response_body)
}