terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.12.0"
    }
  }
}

provider "aws" {
  # Configuration options
}
resource "aws_vpc" "demo_vpc" {
  cidr_block = "20.20.0.0/16"
  tags = {
    Name = "myvpc"
  }
}
resource "aws_subnet" "private" {
  vpc_id     = aws_vpc.demo_vpc.id
  cidr_block = "20.20.0.0/24"

  tags = {
    Name = "private"
  }
   }
  resource "aws_subnet" "public" {
  vpc_id     = aws_vpc.demo_vpc.id
  cidr_block = "20.20.1.0/24"

  tags = {
    Name = "public"
  }
}
resource "aws_internet_gateway" "demoIGW" {
  vpc_id = aws_vpc.demo_vpc.id

  tags = {
    Name = "demoIGW"
  }
}
resource "aws_eip" "Elastic-ip" {
  domain = "vpc"
}

resource "aws_nat_gateway" "demoNAT" {
  allocation_id = aws_eip.Elastic-ip.id
  subnet_id     = aws_subnet.private.id
}
resource "aws_route_table" "MRT" {
  vpc_id = aws_vpc.demo_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.demoIGW.id
  }
}
resource "aws_route_table" "CRT" {
  vpc_id = aws_vpc.demo_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.demoNAT.id
  }
}
resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.MRT.id
}
resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.private.id
  route_table_id = aws_route_table.CRT.id
}
resource "aws_instance" "private-ec2" {
  # ami           = "ami-00ca32bbc84273381"
  instance_type = "t3.micro"

  tags = {
    Name = "HelloWorld"
  }
}

