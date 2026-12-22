packer {
  required_plugins {
    amazon = {
      version = ">=1.1.1"
      source  = "github.com/hashicorp/amazon"
    }
  }
}

locals {
  timestamp = formatdate("YYYY-MM-DD-hh.mm", timestamp())
}

variable "subnet" {
  type    = string
  default = "subnet-06a198b3989e7377f"
}

variable "release_mp" {
  type    = string
  default = env("release_mp")
}

variable "release_si" {
  type    = string
  default = env("release_si")
}

variable "ami_mp_apiedge" {}
variable "ami_mp_apiserver" {}
variable "ami_mp_bancoapi" {}
variable "ami_mp_celcoin" {}
variable "ami_mp_configserver" {}
variable "ami_mp_consoleauth" {}
variable "ami_mp_consolefront" {}
variable "ami_mp_jobcallbacktransaction" {}
variable "ami_mp_jobcanceltransaction" {}
variable "ami_mp_jobfinancialprocess" {}
variable "ami_mp_jobqueueroute" {}
variable "ami_mp_jobuseraccountcreation" {}
variable "ami_mp_jobwithdrawtransaction" {}
variable "ami_mp_consoleapi" {}
variable "ami_mp_apidisput" {}
variable "ami_mip_apiaddressingserviceserver" {}
variable "ami_mip_jobaddressingservice" {}
variable "ami_mip_instantpaymenttransaction" {}