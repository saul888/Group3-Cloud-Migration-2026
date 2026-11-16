resource "openstack_compute_keypair_v2" "k8s" {
  name       = "group3-k8s-key"
  public_key = file("${path.module}/group3-k8s.pub")
}
