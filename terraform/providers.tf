terraform {
  required_version = ">= 1.6.0"

  required_providers {
    libvirt = {
      source  = "dmacvicar/libvirt"
      version = "~> 0.9.9"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }

  backend "http" {
    address        = "http://100.71.34.103/api/v4/projects/4/terraform/state/k8s-cluster"
    lock_address   = "http://100.71.34.103/api/v4/projects/4/terraform/state/k8s-cluster/lock"
    unlock_address = "http://100.71.34.103/api/v4/projects/4/terraform/state/k8s-cluster/lock"
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

provider "libvirt" {
  uri = "qemu:///system"
}
