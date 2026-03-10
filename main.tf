provider "aws" {
  region = "ap-south-1"
}

# Security Group
resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh"
  description = "Allow SSH and App Ports"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 5000
    to_port     = 5000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create Key Pair in AWS
resource "aws_key_pair" "deployer" {
  key_name   = "mumbai-new-key"
  public_key = file("mumbai-new-key.pub")
}

# EC2 Instance
resource "aws_instance" "my-instance" {
  ami           = var.ami
  instance_type = var.instance_type
  key_name      = aws_key_pair.deployer.key_name

  vpc_security_group_ids = [aws_security_group.allow_ssh.id]

  user_data = file("C:\\Users\\SejalPawar\\Desktop\\git-projects\\flask-express-ec2-deployment\\userdata.sh")

  tags = {
    Name = "MyInstance"
  }

  # Connection for provisioners
  connection {
    type        = "ssh"
    user        = "ec2-user"
    private_key = file("mumbai-new-key")
    host        = self.public_ip
  }

  # Copy backend code
  provisioner "file" {
    source      = "backend"
    destination = "/tmp/backend"
  }

  # Copy frontend code
  provisioner "file" {
    source      = "frontend"
    destination = "/tmp/frontend"
  }

  # Copy setup script
  provisioner "file" {
    source      = "user-data.sh"
    destination = "/tmp/user-data.sh"
  }

  # Execute setup script
  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/user-data.sh",
      "sudo /tmp/user-data.sh"
    ]
  }
}