data "yandex_compute_image" "ubuntu-2004" {
  family = "ubuntu-2004-lts"
}

# Веб-сервер
resource "yandex_compute_instance" "web_server" {
  name        = var.web_vm_name
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores  = var.web_vm_cores
    memory = var.web_vm_memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2004.id
      size     = 20
    }
  }

  network_interface {
    subnet_id = "e9b7stmklj8o3tca34dj"
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }
}

# Сервер базы данных
resource "yandex_compute_instance" "db_server" {
  name        = var.db_vm_name
  platform_id = "standard-v3"
  zone        = "ru-central1-a"

  resources {
    cores  = var.db_vm_cores
    memory = var.db_vm_memory
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu-2004.id
      size     = 20
    }
  }

  network_interface {
    subnet_id = "e9b7stmklj8o3tca34dj"
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${file(var.ssh_public_key_path)}"
  }
}