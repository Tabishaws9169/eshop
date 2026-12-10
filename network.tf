# #VPC
# resource "aws_vpc" "h-vpc" {
#   cidr_block = "10.0.0.0/16"
#   tags = {
#     Name = "web-app-vpc"
#   }
# }
# #IGW
# resource "aws_internet_gateway" "h-igw" {
#   vpc_id = aws_vpc.h-vpc.id
# }
# #ROUTE TABLE public
# resource "aws_route_table" "webapp-rt" {
#   vpc_id = aws_vpc.h-vpc.id
#   route {
#     cidr_block = "0.0.0.0/0"
#     gateway_id = aws_internet_gateway.h-igw.id
#   }
#   tags = {
#     Name = "webapp-route-table-out-to-internet"
#   }
# }
# # route table private
# resource "aws_route_table" "private" {
#   vpc_id = aws_vpc.h-vpc.id
#   tags = {
#     Name = "webapp-private-route-table"
#   }
# }
# #SUBNETS
# #making an array of locals
# locals {
#   azs           = ["us-east-1a", "us-east-1b", "us-east-1c", "us-east-1d"]
#   private-cidrs = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24", "10.0.4.0/24"]
#   public-cidrs  = ["10.0.10.0/24", "10.0.20.0/24", "10.0.30.0/24", "10.0.40.0/24"]
# }
# resource "aws_subnet" "public-subnets" {
#   count                   = 4
#   vpc_id                  = aws_vpc.h-vpc.id
#   availability_zone       = local.azs[count.index]
#   cidr_block              = local.public-cidrs[count.index]
#   map_public_ip_on_launch = true
#   tags = {
#     Name = "webapp-public-subnet-${count.index + 1}"
#   }
# }
# resource "aws_subnet" "private-subnets" {
#   vpc_id = aws_vpc.h-vpc.id
#   count  = 4
#   tags = {
#     Name = "webapp-private-subnet ${count.index}"
#   }
#   availability_zone = local.azs[count.index]
#   cidr_block        = local.private-cidrs[count.index]
# }
# #sn ass
# resource "aws_route_table_association" "web-sna" {
#   count          = 4
#   subnet_id      = aws_subnet.public-subnets[count.index].id
#   route_table_id = aws_route_table.webapp-rt.id
# }

# resource "aws_route_table_association" "private" {
#   count          = 4
#   subnet_id      = aws_subnet.private-subnets[count.index].id
#   route_table_id = aws_route_table.private.id
# }

##################### NEW CONFIG ###############################

# Availability Zones
data "aws_availability_zones" "available" {
  state = "available"
  exclude_names = ["us-east-ie"]
}

# VPC
resource "aws_vpc" "h-vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "web-app-vpc"
  }
}

# Internet Gateway
resource "aws_internet_gateway" "h-igw" {
  vpc_id = aws_vpc.h-vpc.id

  tags = {
    Name = "webapp-igw"
  }
}

# Public Route Table
resource "aws_route_table" "webapp-rt" {
  vpc_id = aws_vpc.h-vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.h-igw.id
  }

  tags = {
    Name = "webapp-route-table-out-to-internet"
  }
}

# Private Route Table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.h-vpc.id

  tags = {
    Name = "webapp-private-route-table"
  }
}

# Public Subnets
resource "aws_subnet" "public-subnets" {
  count                   = local.subnet_count
  vpc_id                  = aws_vpc.h-vpc.id
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  cidr_block              = "10.0.${(count.index + 1) * 10}.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "webapp-public-subnet-${count.index + 1}"
  }
}

# Private Subnets
resource "aws_subnet" "private-subnets" {
  count                   = local.subnet_count
  vpc_id                  = aws_vpc.h-vpc.id
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  cidr_block              = "10.0.${count.index + 1}.0/24"
  map_public_ip_on_launch = false

  tags = {
    Name = "webapp-private-subnet-${count.index + 1}"
  }
}

# Public Subnet Associations
resource "aws_route_table_association" "web-sna" {
  count          = length(aws_subnet.public-subnets)
  subnet_id      = aws_subnet.public-subnets[count.index].id
  route_table_id = aws_route_table.webapp-rt.id
}

# Private Subnet Associations
resource "aws_route_table_association" "private" {
  count          = length(aws_subnet.private-subnets)
  subnet_id      = aws_subnet.private-subnets[count.index].id
  route_table_id = aws_route_table.private.id
}

