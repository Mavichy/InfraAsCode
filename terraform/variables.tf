variable "zone" {
  type    = string
  default = "ru-central1-a"
}

variable "ssh_public_key" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "nodes" {
  type = map(number)

  default = {
    master = 4
    worker = 2
  }
}

variable "ssh_cidr" {
  type        = string
  description = "Allowed IP address for SSH"
}