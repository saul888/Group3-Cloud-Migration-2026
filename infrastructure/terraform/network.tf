# Existing DevStack external network
data "openstack_networking_network_v2" "public" {
  name     = "public"
  external = true
}

# Private network for our Kubernetes cluster
resource "openstack_networking_network_v2" "k8s_network" {
  name           = "group3-k8s-network"
  admin_state_up = true
}

# Private subnet
resource "openstack_networking_subnet_v2" "k8s_subnet" {
  name            = "group3-k8s-subnet"
  network_id      = openstack_networking_network_v2.k8s_network.id
  cidr            = "10.30.0.0/24"
  ip_version      = 4
  enable_dhcp     = true
  dns_nameservers = ["8.8.8.8", "1.1.1.1"]
}

# Router connecting our private network to the external network
resource "openstack_networking_router_v2" "k8s_router" {
  name                = "group3-k8s-router"
  admin_state_up      = true
  external_network_id = data.openstack_networking_network_v2.public.id
}

# Connect the subnet to the router
resource "openstack_networking_router_interface_v2" "k8s_router_interface" {
  router_id = openstack_networking_router_v2.k8s_router.id
  subnet_id = openstack_networking_subnet_v2.k8s_subnet.id
}
