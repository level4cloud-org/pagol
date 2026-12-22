resource "kubernetes_storage_class_v1" "gp2_encrypt" {
  metadata {
    name = "gp2-encrypt"
  }
  
  storage_provisioner = "kubernetes.io/aws-ebs"
  reclaim_policy      = "Delete"
  volume_binding_mode = "WaitForFirstConsumer"
  
  parameters = {
    fsType    = "ext4"
    type      = "gp2"
    encrypted = true
    kmsKeyId  = var.kms_key_arn
  }
}