variable "container_name" {
  description = "Name of the application container"
  type        = string
  default     = "devops-platform-api"
}

variable "container_image" {
  description = "Docker image for the application"
  type        = string
  default     = "ghcr.io/pidelsitorus/devops-production-platform:latest"
}

variable "host_port" {
  description = "Host port exposed by the application"
  type        = number
  default     = 18000
}

variable "container_port" {
  description = "Application port inside the container"
  type        = number
  default     = 8000
}
variable "database_url" {
  description = "PostgreSQL connection string"
  type        = string
  sensitive   = true
  nullable    = false
}
