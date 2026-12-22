terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.22.0"
    }

    template = {
      source = "hashicorp/template"
      version = ">= 2.2.0"
    }

    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.23.0"
    }
    
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.11.0"
    }

    kubectl = {
      source  = "gavinbunney/kubectl"
      version = ">= 1.14.0"
    }
  }
}

provider "kubernetes" {
  host                   = data.terraform_remote_state.stack["app-eks"].outputs.cluster_endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.stack["app-eks"].outputs.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.eks.token
}

provider "helm" {
  kubernetes {
    host                   = data.terraform_remote_state.stack["app-eks"].outputs.cluster_endpoint
    cluster_ca_certificate = base64decode(data.terraform_remote_state.stack["app-eks"].outputs.cluster_certificate_authority_data)
    token                  = data.aws_eks_cluster_auth.eks.token
  }
}

provider "kubectl" {
  host                   = data.terraform_remote_state.stack["app-eks"].outputs.cluster_endpoint
  cluster_ca_certificate = base64decode(data.terraform_remote_state.stack["app-eks"].outputs.cluster_certificate_authority_data)
  token                  = data.aws_eks_cluster_auth.eks.token
  load_config_file       = false
}