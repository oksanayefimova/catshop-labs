variable "env" { type = string }
variable "image_digest" { type = string }
variable "edge_network" { type = string }
variable "cat_greeting" { type = string }
variable "web_count" {
  type = number
  default = 2
}
variable "db_password" {
  type = string
  sensitive = true
}
variable "app_secret" {
  type = string
  sensitive = true
}