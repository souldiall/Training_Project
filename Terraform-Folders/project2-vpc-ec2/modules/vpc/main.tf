# To create the vpc
resource "aws_vpc" "vpc-custom" {
    cidr_block = var.vpc_cidr
    tags = {
        Name = "soul-vpc"
    }
}
# To create the subnet
resource "aws_subnet" "subnet-custom" {
    vpc_id = aws_vpc.vpc-custom.id
    cidr_block = var.subnet_cidr
    availability_zone = "us-east-1a"
    tags = {
        Name = "soul-subnet"
    }
}

resource "aws_internet_gateway" "igw-custom" {
    vpc_id = aws_vpc.vpc-custom.id
    tags = {
        Name = "soul-igw"
    }
  
}
resource "aws_route_table" "rt-custom" {
    vpc_id = aws_vpc.vpc-custom.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw-custom.id
    }
}
resource "aws_route_table_association" "rta-custom" {
    subnet_id = aws_subnet.subnet-custom.id
    route_table_id = aws_route_table.rt-custom.id
}
