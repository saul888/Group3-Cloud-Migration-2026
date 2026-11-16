# Allocate a floating IP from DevStack's external network
resource "openstack_networking_floatingip_v2" "k8s" {
  pool = data.openstack_networking_network_v2.public.name
}

# Find the control-plane VM's Neutron port
data "openstack_networking_port_v2" "john" {
  device_id  = openstack_compute_instance_v2.k8s_nodes["john"].id
  network_id = openstack_networking_network_v2.k8s_network.id
}

# Associate the floating IP with the control-plane VM
resource "openstack_networking_floatingip_associate_v2" "john" {
  floating_ip = openstack_networking_floatingip_v2.k8s.address
  port_id     = data.openstack_networking_port_v2.john.id
}
