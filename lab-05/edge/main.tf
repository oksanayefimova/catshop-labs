terraform {
  required_version = ">= 1.6"
  required_providers {
    docker = { source = "kreuzwerker/docker", version = "~> 3.0" }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "edge" { name = "edge" }

resource "docker_image" "nginx" {
  name = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name = "edge"
  image = docker_image.nginx.image_id
  networks_advanced { name = docker_network.edge.name }
  ports {
    internal = 80
    external = var.port
    ip = var.bind_ip
  }
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/edge.conf.tftpl", {
      envs = ["integration", "prod"]
    })
  }
}