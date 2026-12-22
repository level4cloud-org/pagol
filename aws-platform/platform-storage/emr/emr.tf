resource "aws_emrserverless_application" "emr" {
  name          = var.name
  release_label = var.release_label
  type          = var.type

  initial_capacity {
    initial_capacity_type = var.initial_capacity_type
    initial_capacity_config {
      worker_count = var.worker_count
      worker_configuration {
        cpu    = var.worker_configuration_cpu
        disk   = var.worker_configuration_disk
        memory = var.worker_configuration_memory
      }
    }
  }
  

  initial_capacity {
    initial_capacity_type = "Driver"
    initial_capacity_config {
      worker_count = var.worker_count
      worker_configuration {
        cpu    = var.worker_configuration_cpu
        disk   = var.worker_configuration_disk
        memory = var.worker_configuration_memory
      }
    }
  }
  
  maximum_capacity {
    cpu    = var.maximum_capacity_cpu
    disk   = var.maximum_capacity_disk
    memory = var.maximum_capacity_memory
  }

  network_configuration {
    security_group_ids = []
    subnet_ids         = var.network_configuration_subnet_ids
  }

  auto_start_configuration {
    enabled = var.auto_start_configuration_enabled
  }

  auto_stop_configuration {
    enabled = var.auto_stop_configuration_auto_stop_configuration
    idle_timeout_minutes = var.auto_stop_configuration_idle_timeout_minutes
  }
    tags = {
    Name        = "${var.name}-sg"
    Environment = var.environment
  }
}
