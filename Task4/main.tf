provider "yandex" {
  zone      = var.zone
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_vpc_network" "main" {
  name = "future20-vpc"
}

resource "yandex_vpc_subnet" "main" {
  name           = "future20-subnet-a"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.subnet_cidr]
}

resource "yandex_vpc_security_group" "main" {
  name        = "future20-sg"
  description = "Security group for all domain VMs"
  network_id  = yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    description    = "SSH access"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP (internal)"
    v4_cidr_blocks = [var.subnet_cidr]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    v4_cidr_blocks = [var.subnet_cidr]
    port           = 443
  }

  ingress {
    protocol       = "TCP"
    description    = "Kafka (internal)"
    v4_cidr_blocks = [var.subnet_cidr]
    port           = 9092
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outgoing"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_kms_symmetric_key" "media_key" {
  name              = "future20-media-key"
  default_algorithm = "AES_256"
  rotation_period   = "8760h"
}

resource "yandex_storage_bucket" "medical_media" {
  bucket        = "future20-medical-media"
  max_size      = 10737418240
  force_destroy = false

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        kms_master_key_id = yandex_kms_symmetric_key.media_key.id
        sse_algorithm     = "aws:kms"
      }
    }
  }
}

locals {
  user_data = <<-EOF
    #cloud-config
    users:
      - name: ubuntu
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${file(var.ssh_public_key)}
    package_update: true
    packages:
      - docker.io
      - docker-compose
      - htop
      - nginx
      - git
    runcmd:
      - systemctl enable docker
      - systemctl start docker
      - usermod -aG docker ubuntu
      - echo "export PS1='\u@\h:\w\$ '" >> /home/ubuntu/.bashrc
  EOF
}

resource "yandex_compute_disk" "data" {
  for_each = var.instance_configs

  name = "${each.value.name}-data"
  type = "network-ssd"
  size = each.value.data_disk_gb
  zone = var.zone
}

resource "yandex_compute_instance" "domain" {
  for_each = var.instance_configs

  name        = each.value.name
  platform_id = each.value.platform_id
  zone        = var.zone

  resources {
    cores  = each.value.cores
    memory = each.value.memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = each.value.boot_disk_gb
      type     = "network-ssd"
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.data[each.key].id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    security_group_ids = [yandex_vpc_security_group.main.id]
    nat                = true #выключить на ПРОДе
  }

  metadata = {
    user-data = local.user_data
  }

  scheduling_policy {
    preemptible = false
  }
}