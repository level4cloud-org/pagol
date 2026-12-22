variable "auth_map" {
  description = "Map containing AWS authentication information for Kubernetes nodes."
  type = map(string)
}