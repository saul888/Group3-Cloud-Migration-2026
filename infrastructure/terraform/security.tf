resource "openstack_networking_secgroup_v2" "k8s" {
  name        = "group3-k8s-security"
  description = "Security rules for Group 3 Kubernetes nodes"
}

# Allow TCP communication between cluster nodes
resource "openstack_networking_secgroup_rule_v2" "internal_tcp" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "tcp"
  port_range_min    = 0
  port_range_max    = 0
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
}

# Allow UDP communication between cluster nodes
resource "openstack_networking_secgroup_rule_v2" "internal_udp" {
  direction         = "ingress"
  ethertype         = "IPv4"
  protocol          = "udp"
  port_range_min    = 0
  port_range_max    = 0
  remote_ip_prefix  = "10.30.0.0/24"
  security_group_id = openstack_networking_secgroup_v2.k8s.id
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
