#!/bin/bash
set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Развертывание инфраструктуры IaC${NC}"
echo -e "${GREEN}  Yandex Cloud + Terraform + Sansible${NC}"
echo -e "${GREEN}========================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="$PROJECT_DIR/terraform"
ANSIBLE_DIR="$PROJECT_DIR/ansible"
INVENTORY_FILE="$ANSIBLE_DIR/inventory/hosts.ini"

echo -e "\n${YELLOW}=== 1. Проверка окружения ===${NC}"

if ! command -v yc &> /dev/null; then
    echo -e "${RED}ОШИБКА: Yandex Cloud CLI не установлен${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Yandex Cloud CLI найден${NC}"

if ! command -v terraform &> /dev/null; then
    echo -e "${RED}ОШИБКА: Terraform не найден${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Terraform найден${NC}"

if ! python -c "import sansible" &> /dev/null; then
    echo -e "${YELLOW}⚠ Sansible не найден. Устанавливаю...${NC}"
    pip install "sansible[ssh]" --quiet
    echo -e "${GREEN}✓ Sansible установлен${NC}"
else
    echo -e "${GREEN}✓ Sansible найден${NC}"
fi

SSH_KEY_PATH="$HOME/.ssh/yc-iac"
if [ ! -f "$SSH_KEY_PATH" ]; then
    echo -e "${YELLOW}Создаю SSH-ключ...${NC}"
    ssh-keygen -t rsa -b 2048 -f "$SSH_KEY_PATH" -N ""
    echo -e "${GREEN}✓ SSH-ключ создан${NC}"
else
    echo -e "${GREEN}✓ SSH-ключ найден${NC}"
fi

echo -e "\n${YELLOW}=== 2. Авторизация в Yandex Cloud ===${NC}"
export YC_TOKEN=$(yc iam create-token)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

echo -e "\n${YELLOW}=== 3. Запуск Terraform ===${NC}"
cd "$TERRAFORM_DIR"
terraform init
terraform apply -auto-approve

echo -e "\n${YELLOW}=== 4. Получение IP-адресов ===${NC}"
WEB_IP=$(terraform output -raw web_ip 2>/dev/null || echo "")
DB_IP=$(terraform output -raw db_ip 2>/dev/null || echo "")

if [ -z "$WEB_IP" ] || [ -z "$DB_IP" ]; then
    echo -e "${RED}ОШИБКА: Не удалось получить IP-адреса${NC}"
    exit 1
fi

echo -e "Веб-сервер: ${GREEN}$WEB_IP${NC}"
echo -e "Сервер БД: ${GREEN}$DB_IP${NC}"

echo -e "\n${YELLOW}=== 5. Генерация инвентаря ===${NC}"
mkdir -p "$ANSIBLE_DIR/inventory"

cat > "$INVENTORY_FILE" << EOF
[web-server]
$WEB_IP ansible_user=ubuntu ansible_ssh_private_key_file=$SSH_KEY_PATH

[db-server]
$DB_IP ansible_user=ubuntu ansible_ssh_private_key_file=$SSH_KEY_PATH

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

echo -e "\n${YELLOW}=== 6. Ожидание готовности ВМ ===${NC}"
echo "Ожидание 60 секунд..."
sleep 60

echo -e "\n${YELLOW}=== 7. Запуск Sansible ===${NC}"
cd "$ANSIBLE_DIR"
python -m sansible run -i inventory/hosts.ini playbooks/site.yml

if [ $? -eq 0 ]; then
    echo -e "\n${GREEN}========================================${NC}"
    echo -e "${GREEN}  РАЗВЕРТЫВАНИЕ ЗАВЕРШЕНО!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo -e "Откройте в браузере: ${GREEN}http://$WEB_IP${NC}"
else
    echo -e "\n${RED}ОШИБКА: Развертывание не удалось${NC}"
    exit 1
fi