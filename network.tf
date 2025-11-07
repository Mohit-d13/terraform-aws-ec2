resource "aws_vpc" "main_vpc" {
  cidr_block = var.vpc_ip_range

  tags = {
    Name = var.vpc_name
  }
}

resource "aws_subnet" "main_subnet" {
  vpc_id            = aws_vpc.main_vpc.id
  cidr_block        = var.subnet_ip_range
  availability_zone = "ap-south-1a"

  tags = {
    Name = var.subnet_name
  }
}

resource "aws_internet_gateway" "gateway" {
  vpc_id = aws_vpc.main_vpc.id

  tags = {
    Name = "Main-gateway"
  }
}

resource "aws_route_table" "internet_route" {
  vpc_id = aws_vpc.main_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gateway.id
  }

  tags = {
    Name = "Internet-Route"
  }
}

resource "aws_route_table_association" "public_subnet_asso" {
  subnet_id      = aws_subnet.main_subnet.id
  route_table_id = aws_route_table.internet_route.id
}

resource "aws_security_group" "web_sg" {
  for_each    = var.network_conf
  name        = each.value.group_name
  description = "Allow inbound traffic for ssh, webpage and all outbound traffic"
  vpc_id      = aws_vpc.main_vpc.id
  tags = {
    Name = each.value.group_name
  }
}

resource "aws_vpc_security_group_ingress_rule" "inbound_rules" {
  for_each = merge([
    for key, value in var.network_conf : { # iterate both server and there network value
      for port in value.ports :            # iterate over every port in network value
      "${key}-${port}" => {
        sg_id = aws_security_group.web_sg[key].id
        port  = port
      }
    }
  ]...)

  security_group_id = each.value.sg_id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = each.value.port
  to_port           = each.value.port
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "outbound_rules" {
  for_each          = aws_security_group.web_sg
  security_group_id = each.value.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}
