variable "name" {
  description = "The identifier for the proxy."
  type        = string
  default     = ""
}

variable "allow_security_groups" {

}

variable "region" {
  
}

variable "debug_logging" {
  description = "Whether the proxy includes detailed information about SQL statements in its logs"
  type        = bool
}

variable "engine_family" {
  description = "The kind of database engine that the proxy will connect to. Valid values are `MYSQL` or `POSTGRESQL`"
  type        = string
}

variable "idle_client_timeout" {
  description = "The number of seconds that a connection to the proxy can be inactive before the proxy disconnects it"
  type        = number
}

variable "require_tls" {
  description = "A Boolean parameter that specifies whether Transport Layer Security (TLS) encryption is required for connections to the proxy"
  type        = bool
}

variable "vpc_subnet_ids" {
  description = "One or more VPC subnet IDs to associate with the new proxy"
}

variable "port" {

}

variable "cidr_blocks" {
    description = ""
    type = list(string)
}

variable "auth_scheme" {
  description = "The type of authentication that the proxy uses for connections from the proxy to the underlying database. One of `SECRETS`"
  type        = string
  default     = "SECRETS"
}

variable "iam_auth" {
  description = "Whether to require or disallow AWS Identity and Access Management (IAM) authentication for connections to the proxy. One of `DISABLED`, `REQUIRED`"
  type        = string
}

variable "endpoints" {
  
}

variable "account_id" {

}

variable "engine" {

}

variable "secrets" {
  description = "Map of secerets to be used by RDS Proxy for authentication to the database"
  default     = {}
}

variable "target_db_security_groups" {
  
}
# # Proxy Default Target Group
# variable "connection_borrow_timeout" {
#   description = "The number of seconds for a proxy to wait for a connection to become available in the connection pool"
#   type        = number
#   default     = null
# }

# variable "init_query" {
#   description = "One or more SQL statements for the proxy to run when opening each new database connection"
#   type        = string
#   default     = ""
# }

# variable "max_connections_percent" {
#   description = "The maximum size of the connection pool for each target in a target group"
#   type        = number
#   default     = 90
# }

# variable "max_idle_connections_percent" {
#   description = "Controls how actively the proxy closes idle database connections in the connection pool"
#   type        = number
#   default     = 50
# }

# variable "session_pinning_filters" {
#   description = "Each item in the list represents a class of SQL operations that normally cause all later statements in a session using a proxy to be pinned to the same underlying database connection"
#   type        = list(string)
#   default     = []
# }


variable "db_instance_identifier" {
  description = "DB instance identifier"
  type        = string
}

variable "db_cluster_identifier" {
  type = string
}

variable "vpc_id" {

}

# Proxy endpoints
variable "db_proxy_endpoints" {
  description = "Map of DB proxy endpoints to create and their attributes (see `aws_db_proxy_endpoint`)"
  type        = any
  default     = {}
}

variable "log_group_retention_in_days" {
  description = "Specifies the number of days you want to retain log events in the log group"
  type        = number
}

variable "log_group_kms_key_id" {
  description = "The ARN of the KMS Key to use when encrypting log data"
  type        = string
}

variable "custom_secret_kms_key_arn" {

}