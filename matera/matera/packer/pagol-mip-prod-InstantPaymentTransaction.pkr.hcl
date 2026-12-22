source "amazon-ebs" "mip-prod-InstantPaymentTransaction" {
  ami_name             = "pagol-mip-prod-InstantPaymentTransaction-${local.timestamp}"
  instance_type        = "t3.micro"
  region               = "us-east-1"
  source_ami           = var.ami_mip_instantpaymenttransaction
  ssh_username         = "ec2-user"
  vpc_id               = "vpc-016da091bc38d4d17"
  subnet_id            = var.subnet
  iam_instance_profile = "asg-mp-us-east-1"
  tags = {
    "Name"        = "pagol-mip-prod-InstantPaymentTransaction"
    "Environment" = "prod"
    "OS_Version"  = "Amazon Linux 2"
    "Release"     = "${var.release_mp}"
    "Created by"  = "Packer"
  }
}

build {
  sources = [
    "source.amazon-ebs.mip-prod-InstantPaymentTransaction"
  ]
 
  provisioner "shell" {
    inline = ["sudo yum install java-17-amazon-corretto jq -y",
      "sudo useradd mp",
      "sudo mkdir -p /home/mp/logs",
      "sudo aws s3 cp s3://pagol-mp-prod/artifacts/${var.release_mp}/instant-payment-transaction-job.jar /home/mp/meiospagamento/",
      "sudo chown -R mp. /home/mp/",
      "sudo rm -rf /tmp/*"
    ]
  }

  provisioner "shell" {
  inline = ["sudo chown -R ec2-user. /home/mp/"]
  }
  
  provisioner "file" {
  source = "../configs/logback.xml"
  destination = "/home/mp/meiospagamento/"
  }

  provisioner "shell" {
    inline = ["sudo chown -R mp. /home/mp/"]
  }

}
