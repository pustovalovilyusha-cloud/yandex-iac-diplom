terraform {
  required_version = ">= 1.0"
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

provider "yandex" {
  zone      = "ru-central1-a"
  folder_id = "b1g0tgm8j4k1g4hciuem"
}