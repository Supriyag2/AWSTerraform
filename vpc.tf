# VPC resource block
resource "aws_vpc" "vpc3" {
  cidr_block = var.ipaddress
  tags = {
    Name = var.vpcname
  }
}
resource "aws_subnet" "subnet1" {
  vpc_id                  = aws_vpc.vpc3.id
  cidr_block              = "172.0.0.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name = "subnet1"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc3.id

  tags = {
    Name = "${var.vpcname}-igw"
  }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.vpc3.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "${var.vpcname}-public"
  }
}

resource "aws_route_table_association" "public_subnet" {
  subnet_id      = aws_subnet.subnet1.id
  route_table_id = aws_route_table.public.id
}