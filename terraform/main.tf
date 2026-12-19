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

  healthcheck {
    test = [
      "CMD",
      "python",
      "-c",
      "import urllib.request; urllib.request.urlopen('http://127.0.0.1:${var.container_port}/health/ready', timeout=3)"
    ]

    interval     = "15s"
    timeout      = "5s"
    retries      = 3
    start_period = "10s"
  }

  log_driver = "json-file"
  log_opts = {
    max-size = "10m"
    max-file = "3"
  }

  restart = "unless-stopped"
}
