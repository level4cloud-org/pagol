variable "name" {
  description = "Name of this ASG"
}

variable "environment_name" {
  description = "Name of the environment where this ASG will be launched"
}

variable "alb_intenral" {
  description = "elb internal or external"
}

variable "instance_types" {
  description = "Instance type for EC2 nodes"
  type        = list(any)
  default     = []
}

variable "distro" {
  description = "OS Distribution"
  type        = string
  default     = "Windows_Server-2019"
}

variable "on_demand_percentage" {
  description = "Percentage of on-demand intances vs spot"
  default     = 100
}

variable "on_demand_base_capacity" {
  description = "You can designate a base portion of your total capacity as On-Demand. As the group scales, per your settings, the base portion is provisioned first, while additional On-Demand capacity is percentage-based."
  default     = 0
}

variable "vpc_id" {
  description = "VPC ID to deploy the ASG nodes"
}

variable "private_subnet_ids" {
  type        = list(string)
  description = "List of private subnet IDs for ASG nodes and Internal ALB when enabled"
}

variable "public_subnet_ids" {
  type        = list(string)
  description = "List of public subnet IDs for ASG ALB"
}

# Optional Variables

variable "security_group_ids" {
  type        = list(string)
  default     = []
  description = "Extra security groups for instances"
}

variable "security_group_ecs_nodes_outbound_cidrs" {
  type        = list(string)
  default     = ["0.0.0.0/0"]
  description = "ASG Nodes outbound allowed CIDRs for the security group."
}

variable "asg_min" {
  default     = 1
  description = "Min number of instances for autoscaling group"
}

variable "asg_max" {
  default     = 4
  description = "Max number of instances for autoscaling group"
}

variable "asg_protect_from_scale_in" {
  default     = false
  description = "(Optional) Allows setting instance protection. The autoscaling group will not select instances with this setting for termination during scale in events."
}

variable "instance_volume_size_root" {
  description = "Volume size for root volume (in GB)"
  default     = 50
}

variable "ec2_key_enabled" {
  default     = false
  description = "Generate a SSH private key and include in launch template of ASG nodes"
}

variable "alb" {
  default     = true
  description = "Whether to deploy an ALB or not with the ASG."
}

variable "alb_http_listener" {
  default     = true
  description = "Whether to enable HTTP listeners"
}

variable "certificate_arn" {}

variable "extra_certificate_arns" {
  type        = list(string)
  description = "Extra ACM certificates to add to ALB Listeners"
  default     = []
}

variable "alb_enable_deletion_protection" {
  default     = false
  description = "Enable deletion protection for ALBs"
}

variable "alb_ssl_policy" {
  default     = "ELBSecurityPolicy-2016-08"
  type        = string
  description = "The name of the SSL Policy for the listener. Required if protocol is HTTPS or TLS."
}

variable "alb_drop_invalid_header_fields" {
  default     = true
  type        = bool
  description = "Indicates whether HTTP headers with invalid header fields are removed by the load balancer (true) or routed to targets (false)."
}

variable "target_group_arns" {
  default     = []
  type        = list(string)
  description = "List of target groups for ASG to register"
}

variable "asg_health_check_grace_period" {
  default     = 300
  description = "The length of time that Auto Scaling waits before checking an instance's health status. The grace period begins when an instance comes into service"
}

variable "asg_default_cooldown" {
  default     = 300
  description = "The amount of time, in seconds, after a scaling activity completes before another scaling activity can start"
}

variable "lb_access_logs_bucket" {
  type        = string
  default     = ""
  description = "Bucket to store logs from lb access"
}

variable "lb_access_logs_prefix" {
  type        = string
  default     = ""
  description = "Bucket prefix to store lb access logs"
}

variable "enable_schedule" {
  default     = false
  description = "Enables schedule to shut down and start up instances outside business hours"
}

variable "schedule_cron_start" {
  type        = string
  default     = ""
  description = "Cron expression to define when to trigger a start of the auto-scaling group. E.g. '0 20 * * *' to start at 8pm GMT time"
}

variable "schedule_cron_stop" {
  type        = string
  default     = ""
  description = "Cron expression to define when to trigger a stop of the auto-scaling group. E.g. '0 10 * * *' to stop at 10am GMT time"
}

variable "alarm_sns_topics" {
  default     = []
  description = "Alarm topics to create and alert on ASG instance metrics"
}

variable "alarm_alb_latency_anomaly_threshold" {
  description = "ALB Latency anomaly detection width (use 0 to disable this alarm)"
  default     = 2
}

variable "alarm_alb_500_errors_threshold" {
  description = "Max threshold of HTTP 500 errors allowed in a 5 minutes interval (use 0 to disable this alarm)"
  default     = 10
}

variable "alarm_alb_400_errors_threshold" {
  description = "Max threshold of HTTP 4000 errors allowed in a 5 minutes interval (use 0 to disable this alarm)"
  default     = 10
}

variable "alarm_asg_high_cpu_threshold" {
  description = "Max threshold average CPU percentage allowed in a 2 minutes interval (use 0 to disable this alarm)"
  default     = 80
}

variable "vpn_cidr" {
  default     = []
  description = "CIDR of VPN to grant RDP access to ASG nodes"
}

variable "cidr_blocks" {
  default     = []
  description = "CIDR block to grant RDP access to ASG nodes"
}

variable "image_id" {
  type        = string
  description = "AMI ID to be used for the launch template of the ASG"
  default     = ""
}

variable "alarm_prefix" {
  type        = string
  description = "String prefix for cloudwatch alarms. (Optional)"
  default     = "alarm"
}

variable "asg" {
  type        = any
  description = "List of ASG Configurations"
}

variable "vpn_security_group_id" {
  type        = string
  description = "SG of VPN to grant access to ASG nodes"
  default     = ""
}
