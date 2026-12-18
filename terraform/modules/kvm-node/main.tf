resource "libvirt_volume" "vm_disk" {
  name     = "${var.name}.qcow2"
  pool     = var.pool_name
  capacity = var.disk_gib * 1073741824
  target   = { format = { type = "qcow2" } }

  backing_store = {
    path   = var.base_volume_path
    format = { type = "qcow2" }
  }
}

resource "libvirt_cloudinit_disk" "init" {
  name = "${var.name}-cloudinit"

  user_data = templatefile("${path.module}/cloud_init.yaml.tftpl", {
    vm_user        = var.vm_user
    ssh_public_key = var.ssh_public_key
  })

  meta_data = yamlencode({
    instance-id    = var.name
    local-hostname = var.name
  })

  network_config = <<-EOF
    version: 2
    ethernets:
      all-en:
        match:
          name: "en*"
        dhcp4: false
        addresses:
          - ${var.ip}/24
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
  name = "${var.name}-cloudinit.iso"
  pool = var.pool_name
  create = {
    content = {
      url = libvirt_cloudinit_disk.init.path
    }
  }

  lifecycle {
    ignore_changes = [create]
  }
}

resource "libvirt_domain" "vm" {
  name        = var.name
  memory      = var.memory_mib
  memory_unit = "MiB"
  vcpu        = var.vcpu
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
            pool   = libvirt_volume.vm_disk.pool
            volume = libvirt_volume.vm_disk.name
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
            pool   = libvirt_volume.cloudinit.pool
            volume = libvirt_volume.cloudinit.name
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
          address = var.mac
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
