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

resource "libvirt_volume" "vm_disk" {
  for_each = var.nodes

  name     = "${each.key}.qcow2"
  pool     = var.pool_name
  capacity = each.value.disk_gib * 1073741824
  target   = { format = { type = "qcow2" } }

  backing_store = {
    path   = libvirt_volume.ubuntu_base.path
    format = { type = "qcow2" }
  }
}

resource "libvirt_cloudinit_disk" "init" {
  for_each = var.nodes

  name = "${each.key}-cloudinit"

  user_data = templatefile("${path.module}/cloud_init.yaml.tftpl", {
    vm_user        = var.vm_user
    ssh_public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
  })

  meta_data = yamlencode({
    instance-id    = each.key
    local-hostname = each.key
  })

  network_config = <<-EOF
    version: 2
    ethernets:
      all-en:
        match:
          name: "en*"
        dhcp4: false
        addresses:
          - ${each.value.ip}/24
        routes:
          - to: default
            via: 192.168.122.1
        nameservers:
          addresses:
            - 192.168.122.1
            - 1.1.1.1
  EOF
}

resource "libvirt_volume" "cloudinit" {
  for_each = var.nodes

  name = "${each.key}-cloudinit.iso"
  pool = var.pool_name
  create = {
    content = {
      url = libvirt_cloudinit_disk.init[each.key].path
    }
  }
  lifecycle {
    ignore_changes = [create]
  }
}

resource "libvirt_domain" "vm" {
  for_each = var.nodes

  name        = each.key
  memory      = each.value.memory_mib
  memory_unit = "MiB"
  vcpu        = each.value.vcpu
  type        = "kvm"
  running     = true

  cpu = {
    mode = "host-passthrough"
  }

  features = {
    acpi = true
    apic = {}
    pae  = true
  }

  os = {
    type         = "hvm"
    type_arch    = "x86_64"
    type_machine = "q35"
  }

  devices = {
    consoles = [
      {
        type   = "pty"
        target = { type = "serial" }
      }
    ]

    disks = [
      {
        driver = {
          name = "qemu"
          type = "qcow2"
        }
        source = {
          volume = {
            pool   = libvirt_volume.vm_disk[each.key].pool
            volume = libvirt_volume.vm_disk[each.key].name
          }
        }
        target = {
          dev = "vda"
          bus = "virtio"
        }
      },
      {
        device   = "cdrom"
        readonly = true
        source = {
          volume = {
            pool   = libvirt_volume.cloudinit[each.key].pool
            volume = libvirt_volume.cloudinit[each.key].name
          }
        }
        target = {
          dev = "sda"
          bus = "sata"
        }
      }
    ]

    interfaces = [
      {
        model = {
          type = "virtio"
        }
        mac = {
          address = each.value.mac
        }
        source = {
          network = {
            network = "default"
          }
        }
      }
    ]
  }
}
