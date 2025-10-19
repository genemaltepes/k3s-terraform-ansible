variable "ssh_keys" {
    default = <<EOF
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGqvYB/QexitQ3g2xYYP2Cy9P20l69BItmggmVQ47sKu gene@deb13home
EOF
}

variable "masters" {
  description = "Master nodes with predefined IDs IPs"
  type = map(object({
    id = number
    ip = string
  }))
  default = {
    "k3s-master-1" = { id = 210, ip = "192.168.1.210" }
    "k3s-master-2" = { id = 211, ip = "192.168.1.211" }
    "k3s-master-3" = { id = 212, ip = "192.168.1.212" }
  }
}

variable "workers" {
  description = "Worker nodes with predefined IDs and IPs"
  type = map(object({
    id = number
    ip = string
  }))
  default = {
    "k3s-worker-1" = { id = 240, ip = "192.168.1.240" }
    "k3s-worker-2" = { id = 241, ip = "192.168.1.241" }
    "k3s-worker-3" = { id = 242, ip = "192.168.1.242" }
  }
}

#Blank var for use by terraform.tfvars
variable "token_secret" {
}

#Blank var for use by terraform.tfvars
variable "token_id" {
}

