variable "docker_host" { type = string }
variable "port" { type = number }
variable "bind_ip" { type = string }
variable "public_url" { type = string }

variable "web_count" {
  type = number
  default = 3
}