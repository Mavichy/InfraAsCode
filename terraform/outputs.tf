output "external_ips" {
  value = {
    for name, vm in yandex_compute_instance.node :
    name => vm.network_interface[0].nat_ip_address
  }
}

output "internal_ips" {
  value = {
    for name, vm in yandex_compute_instance.node :
    name => vm.network_interface[0].ip_address
  }
}