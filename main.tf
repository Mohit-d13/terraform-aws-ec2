data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = [var.ubuntu_name]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

resource "aws_instance" "app_servers" {
  for_each                    = var.network_conf
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.instance_type
  key_name                    = var.instance_key
  subnet_id                   = aws_subnet.main_subnet.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web_sg[each.key].id]

  tags = {
    Name = each.value.server_name
  }
}

resource "local_file" "create_env_file" {
  depends_on = [aws_instance.app_servers]
  content    = <<-EOF
  BACKEND_URI=http://${aws_instance.app_servers["backend"].private_ip}:5000/submit
  EOF
  filename   = "/home/mohit-d13/.env.frontend"
}

resource "local_file" "create_inventory" {
  depends_on = [aws_instance.app_servers]

  content  = <<-EOF
  %{for name, instance in aws_instance.app_servers~}
  [${name}]
  ${instance.public_ip} ansible_user=ubuntu

  %{endfor~}
  EOF
  filename = "${path.module}/ansible/inventory.ini"
}
