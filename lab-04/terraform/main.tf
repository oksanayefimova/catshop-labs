terraform {
  required_version = ">= 1.6"
  required_providers {
    docker = { source = "kreuzwerker/docker", version = "~> 3.0" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "net" { name = "catshop" }
resource "docker_volume" "pg" { name = "catshop-pg" }

resource "random_password" "db" {
  length  = 24
  special = false
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name  = "db"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=${random_password.db.result}"]
  networks_advanced { name = docker_network.net.name }
  volumes {
    volume_name    = docker_volume.pg.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "web" {
  count    = var.web_count
  name     = "web-${count.index}"
  hostname = "web-${count.index}"
  image    = docker_image.nginx.image_id
  networks_advanced { name = docker_network.net.name }
  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = <<-EOT
      server {
        listen 80;
        location /whoami { return 200 "$hostname\n"; }
        location /health { return 200 "ok\n"; }
      }
    EOT
  }
}

resource "docker_container" "proxy" {
  name  = "proxy"
  image = docker_image.nginx.image_id
  networks_advanced { name = docker_network.net.name }
  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      names = docker_container.web[*].name
    })
  }
}