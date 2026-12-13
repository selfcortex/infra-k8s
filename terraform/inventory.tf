resource "local_file" "kubespray_inventory" {
  filename        = "${path.module}/../inventory/mycluster/inventory.ini"
  file_permission = "0644"

  content = <<-EOT
    [all]
    %{ for name, node in var.nodes ~}
    ${name} ansible_host=${node.ip} ip=${node.ip} access_ip=${node.ip} ansible_user=${var.vm_user} ansible_ssh_common_args='-o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/dev/null'
    %{ endfor ~}

    [kube_control_plane]
    %{ for name, node in var.nodes ~}
    %{ if contains(node.roles, "control-plane") ~}
    ${name}
    %{ endif ~}
    %{ endfor ~}

    [etcd]
    %{ for name, node in var.nodes ~}
    %{ if contains(node.roles, "etcd") ~}
    ${name}
    %{ endif ~}
    %{ endfor ~}

    [kube_node]
    %{ for name, node in var.nodes ~}
    %{ if contains(node.roles, "worker") ~}
    ${name}
    %{ endif ~}
    %{ endfor ~}

    [k8s_cluster:children]
    kube_control_plane
    kube_node
  EOT
}
