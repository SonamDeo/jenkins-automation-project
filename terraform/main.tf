resource "aws_key_pair" "my_key"{
 	key_name = "my_server_key"
 	public_key = file("~/.ssh/terraform-safe-key.pub")
}

resource "aws_instance" "application"{
	ami = data.aws_ami.my_machine.id
	instance_type = "t3.micro"
	key_name = aws_key_pair.my_key.key_name
	vpc_security_group_ids = [aws_security_group.application-sg.id]
	subnet_id = aws_subnet.public.id
	associate_public_ip_address = true
	root_block_device {
   	 volume_size = 10
    	 volume_type = "gp3"
        }
	tags = {
	 Name = "Application Server" 
 	}
}
resource "aws_instance" "jenkins"{
        ami = data.aws_ami.my_machine2.id
        instance_type = "t8i.small"
        key_name = aws_key_pair.my_key.key_name
        vpc_security_group_ids = [aws_security_group.jenkins-sg.id]
	subnet_id = aws_subnet.public.id
	associate_public_ip_address = true
	root_block_device {
    	  volume_size = 65
    	  volume_type = "gp3"
  	}
	tags = {
         Name = "Jenkins Server"
        }

}
resource "aws_vpc" "main"{
	cidr_block = "192.168.0.0/16"
	enable_dns_support = true
	enable_dns_hostnames = true
	tags = {
	  Name = "jenkin-project-vpc"
	}
}
resource "aws_subnet" "public"{
	vpc_id = aws_vpc.main.id
	cidr_block = "192.168.1.0/24"
	availability_zone = "ap-southeast-2a"
	tags = {
    	  Name = "jenkins-project-public-subnet"
  	}	
}
resource "aws_internet_gateway" "my-igw"{
	vpc_id = aws_vpc.main.id
	tags = {
   	  Name = "jenkins-project-igw"
  	}
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my-igw.id
  }

  tags = {
    Name = "jenkins-project-public-rt"
  }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

resource "aws_security_group" "application-sg"{
        name = "ssh and http port"
	description = "ssh open port"
	vpc_id = aws_vpc.main.id
	ingress{
          description = "Allow ssh"
          from_port = 22
	  to_port = 22
	  protocol = "tcp"
	  cidr_blocks = ["0.0.0.0/0"]
	}
	ingress{
   	  description = "Allow http"
	  from_port = 80
	  to_port = 80
 	  protocol = "tcp"
	  cidr_blocks = ["0.0.0.0/0"]
	}
	egress{
          from_port = 0
  	  to_port = 0
          protocol = "-1"
          cidr_blocks = ["0.0.0.0/0"]
	}
}

resource "aws_security_group" "jenkins-sg"{
        name = "ssh port"
        description = "ssh open port"
	vpc_id = aws_vpc.main.id
        ingress{
          description = "Allow ssh"
          from_port = 22
          to_port = 22
          protocol = "tcp"
          cidr_blocks = ["0.0.0.0/0"]
        }
	ingress{
	  description = "Allow jenkin port 8080"
	  from_port = 8080
	  to_port = 8080
   	  protocol = "tcp"
 	  cidr_blocks = ["0.0.0.0/0"]
	}
	egress{
          from_port = 0
          to_port = 0
          protocol = "-1"
          cidr_blocks = ["0.0.0.0/0"]
        }
}

