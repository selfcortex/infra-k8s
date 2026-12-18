resource "libvirt_volume" "ubuntu_base" {
  name   = "k8s-ubuntu-24.04-base.qcow2"
  pool   = var.pool_name
  target = { format = { type = "qcow2" } }

  create = {
    content = {
      url = var.ubuntu_image_url
    }
  }
}

module "nodes" {
  source   = "./modules/kvm-node"
  for_each = var.nodes

  name             = each.key
  ip               = each.value.ip
  mac              = each.value.mac
  vcpu             = each.value.vcpu
  memory_mib       = each.value.memory_mib
  disk_gib         = each.value.disk_gib
  pool_name        = var.pool_name
  base_volume_path = libvirt_volume.ubuntu_base.path
  vm_user          = var.vm_user
  ssh_public_key   = trimspace(file(pathexpand(var.ssh_public_key_path)))
}
