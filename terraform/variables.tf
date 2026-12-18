variable "pool_name" {
  type    = string
  default = "nvme-k8s"
}

variable "vm_user" {
  type    = string
  default = "devops"
}

variable "ssh_public_key_path" {
  type    = string
  default = "~/.ssh/id_ed25519.pub"
}

variable "ubuntu_image_url" {
  type    = string
  default = "https://cloud-images.ubuntu.com/noble/current/noble-server-cloudimg-amd64.img"
}

variable "nodes" {
  description = "Static topology of Kubernetes nodes"
  type = map(object({
    ip         = string
    mac        = string
    vcpu       = number
    memory_mib = number
    disk_gib   = number
    roles      = list(string)
  }))
  default = {
    "k8s-1" = {
      ip         = "192.168.122.61"
      mac        = "52:54:00:12:20:61"
      vcpu       = 2
      memory_mib = 4096
      disk_gib   = 25
      roles      = ["control-plane", "etcd"]
    }
    "k8s-2" = {
      ip         = "192.168.122.62"
      mac        = "52:54:00:12:20:62"
      vcpu       = 2
      memory_mib = 3584
      disk_gib   = 25
      roles      = ["control-plane", "etcd", "worker"]
    }
    "k8s-3" = {
      ip         = "192.168.122.63"
      mac        = "52:54:00:12:20:63"
      vcpu       = 2
      memory_mib = 6144
      disk_gib   = 25
      roles      = ["etcd", "worker"]
    }
    "k8s-4" = {
      ip         = "192.168.122.64"
      mac        = "52:54:00:12:20:64"
      vcpu       = 2
      memory_mib = 3584
      disk_gib   = 25
      roles      = ["control-plane", "etcd"]
    }
    "k8s-5" = {
      ip         = "192.168.122.65"
      mac        = "52:54:00:12:20:65"
      vcpu       = 2
      memory_mib = 5120
      disk_gib   = 25
      roles      = ["worker"]
    }
  }
}
