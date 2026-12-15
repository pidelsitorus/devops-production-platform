resource "docker_image" "api" {
  name         = var.container_image
  keep_locally = true
}

resource "docker_container" "api" {
  name  = var.container_name
  image = docker_image.api.image_id

  env = [
    "DATABASE_URL=${var.database_url}"
  ]

  ports {
    internal = var.container_port
    external = var.host_port
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = "docker_backend"
  }

  restart = "unless-stopped"
}
