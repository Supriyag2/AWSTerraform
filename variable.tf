variable "ipaddress" {
  default = "10.0.0.0/16"
}
variable "vpcname" {
  default = "supriya-vpc"
}

variable "ssh_allowed_cidr" {
  description = "IPv4 CIDR allowed to connect to SSH (port 22); 0.0.0.0/0 allows any IPv4 source."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrhost(var.ssh_allowed_cidr, 0))
    error_message = "ssh_allowed_cidr must be a valid IPv4 CIDR."
  }
}

variable "ec2_key_pair" {
  description = "Name of an existing EC2 key pair in the configured AWS region."
  type        = string
  default     = "vpcdemo"
}

variable "instance_type" {
  description = "EC2 instance type for the Nginx server."
  type        = string
  default     = "t3.micro"
}

