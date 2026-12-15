variable "env" { type = string }
variable "image_digest" { 
    type = string 
    validation {
        condition = can(regex("^sha256:[0-9a-f]{64}$", var.image_digest))
        error_message = "image digest must be a sha256 digest, not a tag"
    }
}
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