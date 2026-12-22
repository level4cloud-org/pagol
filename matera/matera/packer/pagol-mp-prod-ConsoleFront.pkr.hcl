source "amazon-ebs" "mp-prod-ConsoleFront" {
  ami_name             = "pagol-mp-prod-ConsoleFront-${local.timestamp}"
  instance_type        = "t3.micro"
  region               = "us-east-1"
  source_ami           = var.ami_mp_consolefront
  ssh_username         = "ec2-user"
  vpc_id               = "vpc-016da091bc38d4d17"
  subnet_id            = var.subnet
  iam_instance_profile = "asg-mp-us-east-1"
  tags = {
    "Name"        = "pagol-mp-prod-ConsoleFront"
    "Environment" = "prod"
    "OS_Version"  = "Amazon Linux 2"
    "Release"     = "${var.release_mp}"
    "Created by"  = "Packer"
  }
}

build {
  sources = [
    "source.amazon-ebs.mp-prod-ConsoleFront"
  ]
  
  provisioner "shell" {
    inline = ["sudo cp /usr/share/nginx/html/assets/env.js /tmp/",
      "sudo aws s3 sync s3://pagol-mp-prod/artifacts/${var.release_mp}/front/ /usr/share/nginx/html/",
      "sudo cp /tmp/env.js /usr/share/nginx/html/assets/",
      "sudo chown -R nginx. /usr/share/nginx/html/",
      "sudo rm -rf /tmp/*"
    ]
  }
}
