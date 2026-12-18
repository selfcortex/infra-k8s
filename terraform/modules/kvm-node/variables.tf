variable "name" {
  type = string
}

variable "ip" {
  type = string
}

variable "mac" {
  type = string
}

variable "vcpu" {
  type = number
}

variable "memory_mib" {
  type = number
}

variable "disk_gib" {
  type = number
}

variable "pool_name" {
  type = string
}

variable "base_volume_path" {
  type = string
}

variable "vm_user" {
  type = string
}

variable "ssh_public_key" {
  type = string
}
