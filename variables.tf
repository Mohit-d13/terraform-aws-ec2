# ---------------------------------- Instance Configuration ---------------------------------------------

variable "ubuntu_name" {
  type        = string
  description = "Offical image name of the ubuntu ami"
  default     = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"
}

variable "instance_type" {
  type        = string
  description = "Name of EC2 instance type"
  default     = "t2.micro"
}

variable "instance_key" {
  type        = string
  description = "Name of the aws ssh key pair"
  default     = ".aws_rsa"
}

# ----------------------------------- Network Configuration ------------------------------------------------

variable "vpc_name" {
  type        = string
  description = "Name of the vpc"
  default     = "My-Network"
}

variable "vpc_ip_range" {
  type        = string
  description = "Ip and its range for cidr block"
  default     = "13.0.0.0/16"
}

variable "subnet_name" {
  type        = string
  description = "Name of the subnet"
  default     = "Main-Subnet"
}

variable "subnet_ip_range" {
  type        = string
  description = "Ip and its range for cidr block"
  default     = "13.0.1.0/24"
}

variable "network_conf" {
  type = map(object({
    server_name = string
    group_name  = string
    ports       = list(number)
  }))
  description = "Security Groups configuration and Instance name"
  default = {
    frontend = {
      server_name = "Express-front"
      group_name  = "Frontend-Security-Group"
      ports       = [22, 3000]
    }
    backend = {
      server_name = "Flask-back"
      group_name  = "Backend-Security-Group"
      ports       = [22, 5000]
    }
  }
}