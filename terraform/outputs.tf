output "container_name" {
  description = "Application container name"
  value       = docker_container.api.name
}

output "container_id" {
  description = "Application container ID"
  value       = docker_container.api.id
}

output "application_url" {
  description = "Local application URL"
  value       = "http://127.0.0.1:${var.host_port}"
}
