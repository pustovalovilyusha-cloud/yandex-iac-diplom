#!/bin/bash
set -e

# Цветной вывод
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Развертывание инфраструктуры IaC${NC}"
echo -e "${GREEN}  Yandex Cloud + Terraform + Ansible${NC}"
echo -e "${GREEN}========================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="$PROJECT_DIR/terraform"
ANSIBLE_DIR="$PROJECT_DIR/ansible"
INVENTORY_FILE="$ANSIBLE_DIR/inventory/hosts.ini"

# Преобразование путей для WSL
WSL_ANSIBLE_DIR=$(echo "$ANSIBLE_DIR" | sed 's/C:/\/mnt\/c/' | sed 's/\\/\//g')
WSL_INVENTORY_FILE="$WSL_ANSIBLE_DIR/inventory/hosts.ini"

echo -e "\n${YELLOW}=== 1. Проверка окружения ===${NC}"

# Проверка YC CLI
if ! command -v yc &> /dev/null; then
    echo -e "${RED}ОШИБКА: Yandex Cloud CLI не установлен${NC}"
    exit 1
fi

# Проверка авторизации в Yandex Cloud
if ! yc config list &> /dev/null; then
    echo -e "${RED}ОШИБКА: Yandex Cloud CLI не настроен. Запустите 'yc init'${NC}"
    exit 1
fi

# Проверка Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}ОШИБКА: Terraform не найден в PATH${NC}"
    exit 1
fi

# Проверка WSL
if ! wsl echo "WSL OK" &> /dev/null; then
    echo -e "${RED}ОШИБКА: WSL не отвечает${NC}"
    exit 1
fi

echo -e "${GREEN}Окружение проверено успешно${NC}"

echo -e "\n${YELLOW}=== 2. Авторизация Terraform ===${NC}"
export YC_TOKEN=$(yc iam create-token --profile default)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

echo -e "\n${YELLOW}=== 3. Запуск Terraform ===${NC}"
cd "$TERRAFORM_DIR"

echo "terraform init..."
terraform init -quiet

echo "terraform apply..."
terraform apply -auto-approve

echo -e "\n${YELLOW}=== 4. Получение IP-адресов ===${NC}"
WEB_IP=$(terraform output -json 2>/dev/null | jq -r '.web_ip.value')
DB_IP=$(terraform output -json 2>/dev/null | jq -r '.db_ip.value')

if [ -z "$WEB_IP" ] || [ -z "$DB_IP" ] || [ "$WEB_IP" = "null" ] || [ "$DB_IP" = "null" ]; then
    echo -e "${RED}ОШИБКА: Не удалось получить IP-адреса${NC}"
    exit 1
fi

echo -e "Веб-сервер: ${GREEN}$WEB_IP${NC}"
echo -e "Сервер БД: ${GREEN}$DB_IP${NC}"

echo -e "\n${YELLOW}=== 5. Генерация инвентаря Ansible ===${NC}"
mkdir -p "$ANSIBLE_DIR/inventory"

cat > "$INVENTORY_FILE" << EOF
[web-server]
$WEB_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/yc-iac

[db-server]
$DB_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/yc-iac

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

echo -e "Файл инвентаря создан: ${GREEN}$INVENTORY_FILE${NC}"

echo -e "\n${YELLOW}=== 6. Ожидание готовности ВМ ===${NC}"
echo "Ожидание 60 секунд для завершения инициализации cloud-init..."
sleep 60

echo -e "\n${YELLOW}=== 7. Запуск Ansible (через WSL) ===${NC}"
wsl bash -c "cd $WSL_ANSIBLE_DIR && ansible-playbook -i $WSL_INVENTORY_FILE playbooks/site.yml"

if [ $? -eq 0 ]; then
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}  РАЗВЕРТЫВАНИЕ ЗАВЕРШЕНО УСПЕШНО!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "Откройте в браузере: ${GREEN}http://$WEB_IP${NC}"
    echo ""
    echo -e "${YELLOW}Проверка подключения к БД:${NC}"
    echo "ssh ubuntu@$WEB_IP \"psql -h $DB_IP -U pguser -d testdb -c 'SELECT version();'\""
    echo ""
    echo -e "${YELLOW}Для удаления инфраструктуры:${NC}"
    echo "cd $TERRAFORM_DIR && terraform destroy -auto-approve"
else
    echo -e "\n${RED}ОШИБКА: Ansible завершился с ошибкой${NC}"
    exit 1
fi