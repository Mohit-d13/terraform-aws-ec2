output "instances_public_ips" {
  value = { for name, instance in aws_instance.app_servers : name => instance.public_ip }
}

output "backend_private_ip" {
  value = aws_instance.app_servers["backend"].private_ip
}