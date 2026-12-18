moved {
  from = libvirt_volume.vm_disk["k8s-1"]
  to   = module.nodes["k8s-1"].libvirt_volume.vm_disk
}

moved {
  from = libvirt_cloudinit_disk.init["k8s-1"]
  to   = module.nodes["k8s-1"].libvirt_cloudinit_disk.init
}

moved {
  from = libvirt_volume.cloudinit["k8s-1"]
  to   = module.nodes["k8s-1"].libvirt_volume.cloudinit
}

moved {
  from = libvirt_domain.vm["k8s-1"]
  to   = module.nodes["k8s-1"].libvirt_domain.vm
}

moved {
  from = libvirt_volume.vm_disk["k8s-2"]
  to   = module.nodes["k8s-2"].libvirt_volume.vm_disk
}

moved {
  from = libvirt_cloudinit_disk.init["k8s-2"]
  to   = module.nodes["k8s-2"].libvirt_cloudinit_disk.init
}

moved {
  from = libvirt_volume.cloudinit["k8s-2"]
  to   = module.nodes["k8s-2"].libvirt_volume.cloudinit
}

moved {
  from = libvirt_domain.vm["k8s-2"]
  to   = module.nodes["k8s-2"].libvirt_domain.vm
}

moved {
  from = libvirt_volume.vm_disk["k8s-3"]
  to   = module.nodes["k8s-3"].libvirt_volume.vm_disk
}

moved {
  from = libvirt_cloudinit_disk.init["k8s-3"]
  to   = module.nodes["k8s-3"].libvirt_cloudinit_disk.init
}

moved {
  from = libvirt_volume.cloudinit["k8s-3"]
  to   = module.nodes["k8s-3"].libvirt_volume.cloudinit
}

moved {
  from = libvirt_domain.vm["k8s-3"]
  to   = module.nodes["k8s-3"].libvirt_domain.vm
}
