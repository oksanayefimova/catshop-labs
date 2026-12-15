terraform {
  required_version = ">= 1.6"
  required_providers {
    docker = { source = "kreuzwerker/docker", version = "~> 3.0" }
  }
}

resource "docker_network" "net" { name = "${var.env}-net" }
resource "docker_volume" "pg" { name = "${var.env}-pg" }

resource "docker_image" "postgres" { 
  name = "postgres:16-alpine"
  keep_locally = true 
}

resource "docker_image" "nginx" {
  name = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_image" "app" {
  name = "ghcr.io/oksanayefimova/catshop-lab05@${var.image_digest}"
  keep_locally = true
}

resource "docker_container" "db" {
  name = "${var.env}-db"
  image = docker_image.postgres.image_id
  env = ["POSTGRES_PASSWORD=${var.db_password}"]
  networks_advanced { name = docker_network.net.name }
  volumes {
    volume_name = docker_volume.pg.name
    container_path = "/var/lib/postgresql/data"
  }
}

resource "docker_container" "web" {
  count = var.web_count
  name = "${var.env}-web-${count.index}"
  hostname = "web-${count.index}"
  image = docker_image.app.image_id
  env = [
    "APP_ENV=${var.env}",
    "CAT_GREETING=${var.cat_greeting}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=postgresql://postgres:${var.db_password}@${var.env}-db:5432/postgres",
    "IMAGE_DIGEST=${var.image_digest}",
  ]
  networks_advanced { name = docker_network.net.name }
}

resource "docker_container" "proxy" {
  name = "${var.env}-proxy"
  image = docker_image.nginx.image_id
  networks_advanced { name = docker_network.net.name }
  networks_advanced { name = var.edge_network }
  upload {
    file = "/etc/nginx/conf.d/default.conf"
    content = templatefile("${path.module}/nginx.conf.tftpl", {
      names = docker_container.web[*].name
    })
  }
}