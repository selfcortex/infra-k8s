output "nodes" {
  value = {
    for name, node in var.nodes : name => {
      ip    = node.ip
      roles = node.roles
      ssh   = "ssh ${var.vm_user}@${node.ip}"
    }
  }
}
