resource "aws_vpc" "custom" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = {
    Name = "CustomVPC"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.custom.id
  tags = {
    Name = "igw"
  }
}

resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)
  vpc_id = aws_vpc.custom.id
  cidr_block = var.public_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  map_public_ip_on_launch = true
  tags = {
    Name = "public-subnet-${count.index + 1}"
  }
}

resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id = aws_vpc.custom.id
  cidr_block = var.private_subnet_cidrs[count.index]
  availability_zone = var.availability_zones[count.index]
  tags = {
    Name = "private-subnet-${count.index + 1}"
  }
}

resource "aws_eip" "nat_elastic_ip" {
  domain = "vpc"
  tags = {
    Name = "nat-gateway-ip"
  }
}

resource "aws_nat_gateway" "nat" {
  allocation_id = aws_eip.nat_elastic_ip.id
  subnet_id = aws_subnet.public[0].id
  depends_on = [aws_internet_gateway.igw]
  tags = {
    Name = "nat-gateway"
  }
}

resource "aws_route_table" "public_rt" {
    vpc_id = aws_vpc.custom.id
    route {
	cidr_block = "0.0.0.0/0"
	gateway_id = aws_internet_gateway.igw.id
    }

    tags = {
	Name = "Routing to igw"
    }
}

resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.custom.id

    route {
	cidr_block = "0.0.0.0/0"
	nat_gateway_id = aws_nat_gateway.nat.id
    }

    tags = {
	Name = "Routing to nat"
    }
}

resource "aws_route_table_association" "public" {
    count = length(aws_subnet.public)
    subnet_id = aws_subnet.public[count.index].id
    route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "private" {
    count = length(aws_subnet.private)
    subnet_id = aws_subnet.private[count.index].id
    route_table_id = aws_route_table.private_rt.id
}
