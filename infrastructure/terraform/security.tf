resource "openstack_networking_secgroup_v2" "k8s" {
  name        = "group3-k8s-security"
  description = "Security rules for Group 3 Kubernetes nodes"
}

# Allow ICMP for network troubleshooting
resource "openstack_networking_secgroup_rule_v2" "internal_icmp" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "icmp"
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Allow SSH from the OpenStack external network
resource "openstack_networking_secgroup_rule_v2" "ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "172.24.4.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Explicit SSH access between Kubernetes nodes
resource "openstack_networking_secgroup_rule_v2" "internal_ssh" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 22
  port_range_max    = 22
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Kubernetes API server
resource "openstack_networking_secgroup_rule_v2" "kubernetes_api" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 6443
  port_range_max    = 6443
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Kubernetes kubelet API
resource "openstack_networking_secgroup_rule_v2" "kubelet" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 10250
  port_range_max    = 10250
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Calico Typha
resource "openstack_networking_secgroup_rule_v2" "calico_typha" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 5473
  port_range_max    = 5473
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Calico VXLAN encapsulation between nodes
resource "openstack_networking_secgroup_rule_v2" "calico_vxlan" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "udp"
  port_range_min    = 4789
  port_range_max    = 4789
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Traefik HTTP NodePort - accessible only from the DevStack host
resource "openstack_networking_secgroup_rule_v2" "traefik_http" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 30080
  port_range_max    = 30080
  remote_ip_prefix  = "172.24.4.1/32"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Traefik HTTPS NodePort - accessible only from the DevStack host
resource "openstack_networking_secgroup_rule_v2" "traefik_https" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 30443
  port_range_max    = 30443
  remote_ip_prefix  = "172.24.4.1/32"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Flash Tans application NodePort - direct Phase 3 validation via Floating IP.
# Restrict to the DevStack host (Neutron external gateway) only; the public
# application remains exposed via Traefik on 30080/30443, not this raw port.
resource "openstack_networking_secgroup_rule_v2" "flashtans_app_nodeport" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 30300
  port_range_max    = 30300
  remote_ip_prefix  = "172.24.4.1/32"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}
