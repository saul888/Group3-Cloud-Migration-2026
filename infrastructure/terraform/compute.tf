locals {
  k8s_nodes = {
    john   = "control-plane"
    denzel = "worker"
    keza   = "worker"
  }
}

resource "openstack_compute_instance_v2" "k8s_nodes" {
  for_each = local.k8s_nodes

  name        = each.key
  image_name  = "ubuntu-24.04"
  flavor_name = "m1.medium"
  key_pair    = openstack_compute_keypair_v2.k8s.name

  security_groups = [
    openstack_networking_secgroup_v2.k8s.name
  ]

  network {
    uuid = openstack_networking_network_v2.k8s_network.id
  }

  metadata = {
    kubernetes_role = each.value
    project         = "group3"
  }

  depends_on = [
    openstack_networking_router_interface_v2.k8s_router_interface
  ]
}
