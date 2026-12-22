locals {
  inputs = {
    api_gateway       = yamldecode(file("./inputs/${terraform.workspace}/api-gateway.yaml"))
  }
}