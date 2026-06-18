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

variable "ssh_public_key_path" {
  description = "Путь к публичному SSH-ключу"
  type        = string
  default     = "~/.ssh/yc-iac.pub"
}