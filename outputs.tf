output "web_ip" {
  description = "Публичный IP-адрес веб-сервера"
  value       = yandex_compute_instance.web_server.network_interface[0].nat_ip_address
}

output "db_ip" {
  description = "Публичный IP-адрес сервера базы данных"
  value       = yandex_compute_instance.db_server.network_interface[0].nat_ip_address
}

output "web_ssh_cmd" {
  description = "Команда для SSH-подключения к веб-серверу"
  value       = "ssh ubuntu@${yandex_compute_instance.web_server.network_interface[0].nat_ip_address}"
}

output "db_ssh_cmd" {
  description = "Команда для SSH-подключения к серверу БД"
  value       = "ssh ubuntu@${yandex_compute_instance.db_server.network_interface[0].nat_ip_address}"
}