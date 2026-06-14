# Создание облачной сети
resource "yandex_vpc_network" "iac-network" {
  name = "iac-network"
}

# Создание подсети
resource "yandex_vpc_subnet" "iac-subnet" {
  name           = "iac-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.iac-network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

# Создание загрузочного диска для веб-сервера
resource "yandex_compute_disk" "web-boot-disk" {
  name     = "${var.web_vm_name}-boot-disk"
  type     = "network-hdd"
  zone     = var.zone
  size     = var.web_disk_size
  image_id = data.yandex_compute_image.ubuntu-2004.image_id
}

# Создание загрузочного диска для сервера БД
resource "yandex_compute_disk" "db-boot-disk" {
  name     = "${var.db_vm_name}-boot-disk"
  type     = "network-hdd"
  zone     = var.zone
  size     = var.db_disk_size
  image_id = data.yandex_compute_image.ubuntu-2004.image_id
}

# Веб-сервер
resource "yandex_compute_instance" "web_server" {
  name        = var.web_vm_name
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = var.web_vm_cores
    memory = var.web_vm_memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.web-boot-disk.id
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.iac-subnet.id
    nat       = true  # Публичный IP-адрес
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init.tpl", {
      ssh_public_key = file(var.ssh_public_key)
    })
  }
}

# Сервер базы данных
resource "yandex_compute_instance" "db_server" {
  name        = var.db_vm_name
  platform_id = "standard-v3"
  zone        = var.zone

  resources {
    cores  = var.db_vm_cores
    memory = var.db_vm_memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.db-boot-disk.id
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.iac-subnet.id
    nat       = true  # Публичный IP-адрес
  }

  metadata = {
    user-data = templatefile("${path.module}/cloud-init.tpl", {
      ssh_public_key = file(var.ssh_public_key)
    })
  }
}

# Получение последнего образа Ubuntu 20.04 LTS
data "yandex_compute_image" "ubuntu-2004" {
  family = var.image_family
}