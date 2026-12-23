# infra-k8s

Infrastructure as Code for an HA Kubernetes cluster on KVM (`3 control-plane + etcd` + `2 workers` + `kube-vip`), provisioned with **OpenTofu**, **Kubespray**, and **Ansible**.

## Architecture

| Node | IP | Role | Resources |
|---|---|---|---|
| `k8s-1` | `192.168.122.61` | `control-plane`, `etcd` (`NoSchedule`) | 2 vCPU / 4 GiB |
| `k8s-2` | `192.168.122.62` | `control-plane`, `etcd` (`NoSchedule`) | 2 vCPU / 3.5 GiB |
| `k8s-4` | `192.168.122.64` | `control-plane`, `etcd` (`NoSchedule`) | 2 vCPU / 3.5 GiB |
| `k8s-3` | `192.168.122.63` | `worker` | 2 vCPU / 6 GiB |
| `k8s-5` | `192.168.122.65` | `worker` | 2 vCPU / 5 GiB |

* **API VIP:** `192.168.122.60:6443` (`kube-vip`, ARP mode on `enp1s0`).
* **Stack:** Kubernetes `v1.36.4`, `containerd 2.3.5`, `Calico` (VXLAN), `MetalLB` (L2 pool `192.168.122.240–250`), `Traefik` Ingress.

## Key Practices

* **Reusable OpenTofu module** (`terraform/modules/kvm-node/`): migrates live VMs via `moved` blocks without destroy/recreate; `lifecycle { ignore_changes = [create] }` prevents `cloud-init` ISO churn after host reboots.
* **Remote State & Locking:** GitLab HTTP backend (`master` protected, MR-only workflow).
* **Kubespray fixes persisted in Git:** `upstream_dns_servers` (avoids `nodelocaldns` ↔ `systemd-resolved` loop), `kube_proxy_strict_arp: true` (IPVS + MetalLB), `kube_vip_*` settings.
* **Private CA TLS trust (`ansible/configure-registry.yml`):** distributes the public root CA (`expvm-ca.crt`) to OS trust stores and `/etc/containerd/certs.d/` — no `insecure` / `skip_verify` registry flags.
* **CI pipeline:** `gitleaks` (full history) → `tofu_check` (`fmt` + `validate` with cached providers) / `yaml_check` → manual `mirror_github` (Deploy Key, `master` only).

## Usage

```bash
source ~/.tofu-gitlab.env
cd terraform
tofu init
tofu plan
```
