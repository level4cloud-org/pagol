locals {
  inputs = {
    ec2               = yamldecode(file("./inputs/${terraform.workspace}/ec2.yaml"))
    load_balancer     = yamldecode(file("./inputs/${terraform.workspace}/load-balancer.yaml"))
    cognito           = yamldecode(file("./inputs/${terraform.workspace}/cognito.yaml"))
  }
}