resource "yandex_vpc_network" "network" {
  name = "iac-network"
}

resource "yandex_vpc_subnet" "subnet" {
  name           = "iac-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_subnet" "master" {
  name           = "iac-subnet-master"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["10.10.1.0/24"]
}

resource "yandex_vpc_security_group" "nodes" {
  name       = "iac-security-group"
  network_id = yandex_vpc_network.network.id

  ingress {
    protocol       = "TCP"
    port           = 22
    v4_cidr_blocks = [var.ssh_cidr]
  }

  ingress {
    protocol          = "ANY"
    predefined_target = "self_security_group"
  }

  egress {
    protocol       = "ANY"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_instance" "node" {
  for_each = var.nodes

  name        = each.key
  hostname    = each.key
  platform_id = "standard-v3"
  zone        = each.key == "master" ? "ru-central1-d" : var.zone
  resources {
    cores  = 2
    memory = each.value
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 20
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = each.key == "master" ? yandex_vpc_subnet.master.id : yandex_vpc_subnet.subnet.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.nodes.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${trimspace(file(pathexpand(var.ssh_public_key)))}"
  }
}