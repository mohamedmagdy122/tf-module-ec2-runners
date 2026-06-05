data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_security_group" "runners" {
  name        = "${var.name}-runners-sg"
  description = "Security group for GitHub Actions runners"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.name}-runners-sg" }
}

resource "aws_iam_instance_profile" "runners" {
  name = "${var.name}-runners-profile"
  role = aws_iam_role.runners.name
}

resource "aws_iam_role" "runners" {
  name = "${var.name}-runners-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "runners_ecr" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess"
  role       = aws_iam_role.runners.name
}

resource "aws_instance" "runners" {
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  key_name               = var.key_name
  iam_instance_profile   = aws_iam_instance_profile.runners.name
  vpc_security_group_ids = [aws_security_group.runners.id]

  user_data = base64encode(<<-USERDATA
    #!/bin/bash
    apt-get update -y
    apt-get install -y curl git jq
    USERDATA
  )

  tags = {
    Name        = "${var.name}-runner-${count.index + 1}"
    Environment = var.environment
  }
}

resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tpl", {
    runner_ips = aws_instance.runners[*].private_ip
  })
  filename = "${path.root}/ansible/inventory.ini"
}
