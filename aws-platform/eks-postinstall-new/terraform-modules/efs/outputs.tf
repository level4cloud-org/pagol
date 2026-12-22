output "storage_class_name" {
  description = "The name of the Kubernetes Storage Class for EFS."
  value       = kubernetes_storage_class_v1.efs.metadata[0].name
}