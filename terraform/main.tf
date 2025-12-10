# ==============================================================================
# Homework #4: Prometheus + Grafana Monitoring Infrastructure
# Yandex Cloud Terraform Configuration
# ==============================================================================

terraform {
  required_version = ">= 1.0.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.129.0"
    }
  }
}

provider "yandex" {
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = var.yc_folder_id
  zone      = var.yc_zone
}

locals {
  ssh_key = file(var.ssh_public_key_path)
  cloud_init = <<-EOF
    #cloud-config
    users:
      - name: ubuntu
        sudo: ALL=(ALL) NOPASSWD:ALL
        shell: /bin/bash
        ssh_authorized_keys:
          - ${file(var.ssh_public_key_path)}
    EOF
}

# ==============================================================================
# Network Configuration
# ==============================================================================

resource "yandex_vpc_network" "monitoring_network" {
  name        = "monitoring-network"
  description = "Network for monitoring infrastructure"
}

resource "yandex_vpc_subnet" "monitoring_subnet" {
  name           = "monitoring-subnet"
  zone           = var.yc_zone
  network_id     = yandex_vpc_network.monitoring_network.id
  v4_cidr_blocks = ["10.10.10.0/24"]
}

# ==============================================================================
# Monitoring Server (Prometheus + Grafana)
# ==============================================================================

resource "yandex_compute_instance" "monitoring" {
  name        = "monitoring-server"
  hostname    = "monitoring"
  platform_id = "standard-v3"
  zone        = var.yc_zone

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.ubuntu_image_id
      size     = 30
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.monitoring_subnet.id
    nat       = true
  }

  metadata = {
    user-data = local.cloud_init
  }

  scheduling_policy {
    preemptible = var.use_preemptible
  }

  labels = {
    environment = "monitoring"
    role        = "prometheus-grafana"
    project     = "homework4"
  }
}

# ==============================================================================
# GitLab Runner Server
# ==============================================================================

resource "yandex_compute_instance" "gitlab_runner" {
  name        = "gitlab-runner"
  hostname    = "gitlab-runner"
  platform_id = "standard-v3"
  zone        = var.yc_zone

  resources {
    cores         = 2
    memory        = 4
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.ubuntu_image_id
      size     = 30
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.monitoring_subnet.id
    nat       = true
  }

  metadata = {
    user-data = local.cloud_init
  }

  scheduling_policy {
    preemptible = var.use_preemptible
  }

  labels = {
    environment = "ci"
    role        = "gitlab-runner"
    project     = "homework4"
  }
}

# ==============================================================================
# Application Server (Staging)
# ==============================================================================

resource "yandex_compute_instance" "app_staging" {
  name        = "app-staging"
  hostname    = "app-staging"
  platform_id = "standard-v3"
  zone        = var.yc_zone

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.ubuntu_image_id
      size     = 15
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.monitoring_subnet.id
    nat       = true
  }

  metadata = {
    user-data = local.cloud_init
  }

  scheduling_policy {
    preemptible = var.use_preemptible
  }

  labels = {
    environment = "staging"
    role        = "application"
    project     = "homework4"
  }
}

# ==============================================================================
# Application Server (Production)
# ==============================================================================

resource "yandex_compute_instance" "app_production" {
  name        = "app-production"
  hostname    = "app-production"
  platform_id = "standard-v3"
  zone        = var.yc_zone

  resources {
    cores         = 2
    memory        = 2
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.ubuntu_image_id
      size     = 15
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.monitoring_subnet.id
    nat       = true
  }

  metadata = {
    user-data = local.cloud_init
  }

  scheduling_policy {
    preemptible = var.use_preemptible
  }

  labels = {
    environment = "production"
    role        = "application"
    project     = "homework4"
  }
}
