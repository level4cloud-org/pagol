source "amazon-ebs" "mp-prod-JobUserAccountCreation" {
  ami_name             = "pagol-mp-prod-JobUserAccountCreation-${local.timestamp}"
  instance_type        = "t3.micro"
  region               = "us-east-1"
  source_ami           = var.ami_mp_jobuseraccountcreation
  ssh_username         = "ec2-user"
  vpc_id               = "vpc-016da091bc38d4d17"
  subnet_id            = var.subnet
  iam_instance_profile = "asg-mp-us-east-1"
  tags = {
    "Name"        = "pagol-mp-prod-JobUserAccountCreation"
    "Environment" = "prod"
    "OS_Version"  = "Amazon Linux 2"
    "Release"     = "${var.release_mp}"
    "Created by"  = "Packer"
  }
}

build {
  sources = [
    "source.amazon-ebs.mp-prod-JobUserAccountCreation"
  ]

  provisioner "shell" {
    inline = ["sudo aws s3 cp s3://pagol-mp-prod/artifacts/${var.release_mp}/user-account-creation-job.jar /home/mp/meiospagamento/",
      "sudo yum install jq -y",
      "sudo chown -R mp. /home/mp/",
      "sudo rm -rf /home/mp/logs/*",
      "sudo rm -rf /home/mp/meiospagamento/nohup.out",
      "sudo rm -rf /home/mp/meiospagamento/application.yaml",
      "sudo rm -rf /tmp/*"
    ]
  }
}
