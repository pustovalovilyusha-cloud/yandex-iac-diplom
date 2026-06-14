# Общие переменные
variable "cloud_id" {
  description = "Идентификатор облака Yandex Cloud"
  type        = string
  default     = ""  # Будет взят из переменной окружения YC_CLOUD_ID
}

variable "folder_id" {
  description = "Идентификатор каталога"
  type        = string
  default     = ""  # Будет взят из переменной окружения YC_FOLDER_ID
}

variable "zone" {
  description = "Зона доступности"
  type        = string
  default     = "ru-central1-a"
}

# Переменные для веб-сервера
variable "web_vm_name" {
  description = "Имя виртуальной машины веб-сервера"
  type        = string
  default     = "web-server"
}

variable "web_vm_cores" {
  description = "Количество vCPU для веб-сервера"
  type        = number
  default     = 2
}

variable "web_vm_memory" {
  description = "Объём RAM для веб-сервера (ГБ)"
  type        = number
  default     = 2
}

variable "web_disk_size" {
  description = "Размер диска веб-сервера (ГБ)"
  type        = number
  default     = 20
}

# Переменные для сервера базы данных
variable "db_vm_name" {
  description = "Имя виртуальной машины сервера БД"
  type        = string
  default     = "db-server"
}

variable "db_vm_cores" {
  description = "Количество vCPU для сервера БД"
  type        = number
  default     = 2
}

variable "db_vm_memory" {
  description = "Объём RAM для сервера БД (ГБ)"
  type        = number
  default     = 2
}

variable "db_disk_size" {
  description = "Размер диска сервера БД (ГБ)"
  type        = number
  default     = 20
}

# Переменные для образа ОС и SSH
variable "image_family" {
  description = "Семейство образа ОС"
  type        = string
  default     = "ubuntu-2004-lts"
}

variable "ssh_public_key" {
  description = "Путь к публичному SSH-ключу"
  type        = string
  default     = "~/.ssh/yc-iac.pub"
}