# IAM Role EC2
resource "aws_iam_instance_profile" "vpn" {
  name = "${var.name}-instance-profile"
  role = aws_iam_role.vpn.name
}

resource "aws_iam_role" "vpn" {
  name                 = "${var.name}-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "vpn" {
  count      = length(var.instance_config.managed_policies)
  role       = aws_iam_role.vpn.name
  policy_arn = var.instance_config.managed_policies[count.index]
}

# SG
resource "aws_security_group" "vpn" {
  name_prefix = "${var.name}-sg"
  vpc_id      = var.vpc_id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  dynamic "ingress" {
    for_each = var.instance_config.ingress_rules
    content {
      from_port       = ingress.value.from_port
      to_port         = ingress.value.to_port
      protocol        = ingress.value.protocol
      description     = ingress.value.name
      cidr_blocks     = length(ingress.value.cidr_blocks) > 0 ? ingress.value.cidr_blocks : null
      security_groups = length(ingress.value.security_group_ids) > 0 ? ingress.value.security_group_ids : null
    }
  }

  tags = {
    Name = "${var.name}-sg"
  }
}

# Network Interface
resource "aws_network_interface" "nic" {
  subnet_id   = var.private_subnet_ids[0]
  security_groups = [
    aws_security_group.vpn.id
  ]
}

# SSH Key Pair
resource "tls_private_key" "vpn" {
  count      = var.instance_config.create_key_pair ? 1 : 0
  algorithm  = "RSA"
  rsa_bits   = 4096
}

resource "aws_key_pair" "vpn" {
  count      = var.instance_config.create_key_pair ? 1 : 0
  public_key = tls_private_key.vpn[0].public_key_openssh
  key_name   = "key-pritunl-vpn-instance"
}

# AMI
data "aws_ami" "ubuntu" {
  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  owners = ["amazon"]  # Amazon Linux 2 owned by Amazon
}

# EC2
resource "aws_instance" "vpn" {
  ami                    = "ami-0c0d87e8c390e97d2" #data.aws_ami.ubuntu.id
  instance_type          = var.instance_config.instance_type
  key_name               = var.instance_config.create_key_pair ? aws_key_pair.vpn[0].id : null
  monitoring             = var.instance_config.monitoring
  iam_instance_profile   = aws_iam_instance_profile.vpn.id

  network_interface {
    network_interface_id = aws_network_interface.nic.id
    device_index         = 0
  }
  
  root_block_device {
    volume_size = var.instance_config.volume_size
    volume_type = var.instance_config.volume_type
    encrypted   = true
  }

  tags = var.instance_config.tags

  user_data = var.instance_config.cloud_init_file.enabled ? base64encode(file("${path.module}/template/${var.instance_config.cloud_init_file.name}")) : null
}