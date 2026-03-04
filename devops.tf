terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.34.0"
    }
  }
}

provider "aws" {
  # Configuration options
  region = "ap-south-1"
}

resource "aws_vpc" "Devopss" {
    cidr_block = "171.0.0.0/16"
    enable_dns_hostnames = true

    tags = {
      Name ="Devops_VPC"
    }
  
}
resource "aws_subnet" "DevopsSUB" {
    vpc_id = aws_vpc.Devopss.id
    cidr_block = "171.0.0.0/17"
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = true

    tags = {
      Name = "Devops_SUB1"
    }

}
resource "aws_subnet" "DevopsSUB2" {
    vpc_id = aws_vpc.Devopss.id
    cidr_block = "171.0.128.0/18"
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = true

    tags = {
      Name = "Devops_SUB2"
    }
  
}
resource "aws_subnet" "DevopsSUB3" {
    vpc_id = aws_vpc.Devopss.id
    cidr_block = "171.0.192.0/27"
    availability_zone = "ap-south-1a"
    map_public_ip_on_launch = true

    tags = {
      Name = "Devops_SUB3"
    }
  
}
resource "aws_internet_gateway" "DevopsIGW" {
    vpc_id = aws_vpc.Devopss.id

    tags = {
      Name = "Devops_IGW"
    }

}
resource "aws_route_table" "DevopsRT" {
    vpc_id = aws_vpc.Devopss.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.DevopsIGW.id
    }
    tags = {
      Name = "Devops_RT"
    }
  
}
resource "aws_route_table_association" "associate" {
    subnet_id = aws_subnet.DevopsSUB.id
    route_table_id = aws_route_table.DevopsRT.id

  
}

resource "aws_route_table_association" "associate2" {
    subnet_id = aws_subnet.DevopsSUB2.id
    route_table_id = aws_route_table.DevopsRT.id

}

resource "aws_route_table_association" "associate3" {
    subnet_id = aws_subnet.DevopsSUB3.id
    route_table_id = aws_route_table.DevopsRT.id
}
  
resource "aws_security_group" "DevopsST" {
    name = "Security"
    vpc_id = aws_vpc.Devopss.id

    #inbound
    ingress {
        from_port = 22
        to_port = 22
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    ingress {
        from_port = 80
        to_port = 80
        protocol = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
    }

    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
    }
  
}
resource "aws_key_pair" "Devkey" {
    key_name = "mynewkey"
    public_key = file("Devkey.pub")
    
}
resource "aws_instance" "Devinstance" {
    ami = "ami-019715e0d74f695be"
    instance_type = "t3.micro"
    subnet_id = aws_subnet.DevopsSUB.id
    vpc_security_group_ids = [aws_security_group.DevopsST.id]
    key_name = aws_key_pair.Devkey.id
    user_data = file("dev.sh")

    tags = {
        Name = "Devops_instance"
    }

}

output "public_ip" {
    value = aws_instance.Devinstance.public_ip
  
}
