resource "aws_security_group" "app_sg" {
  name        = "ha-app-sg"
  description = "Allow HTTP traffic to application tier"
  vpc_id      = aws_vpc.ha_vpc.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "ha-app-sg"
  }
}

resource "aws_instance" "app_1a" {
  ami                    = "ami-0c55b159cbfafe1f0"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_a.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  tags = {
    Name = "ha-app-node-1a"
    AZ   = "us-east-1a"
  }
}

resource "aws_instance" "app_1b" {
  ami                    = "ami-0c55b159cbfafe1f0"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.private_b.id
  vpc_security_group_ids = [aws_security_group.app_sg.id]

  tags = {
    Name = "ha-app-node-1b"
    AZ   = "us-east-1b"
  }
}
