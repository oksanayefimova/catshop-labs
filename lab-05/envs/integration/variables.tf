variable "docker_host" { type = string }
variable "port" { type = number }
variable "bind_ip" { type = string }
variable "public_url"  { type = string }

variable "image_digest" { type = string }
variable "cat_greeting" { type = string }

variable "db_password" { 
  type = string
  sensitive = true 
}
variable "app_secret" { 
  type = string
  sensitive = true 
}

