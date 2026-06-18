#!/bin/bash
set -e

<<<<<<< HEAD
=======
# Цветной вывод
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Развертывание инфраструктуры IaC${NC}"
<<<<<<< HEAD
echo -e "${GREEN}  Yandex Cloud + Terraform + Sansible${NC}"
=======
echo -e "${GREEN}  Yandex Cloud + Terraform + Ansible${NC}"
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
echo -e "${GREEN}========================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="$PROJECT_DIR/terraform"
ANSIBLE_DIR="$PROJECT_DIR/ansible"
INVENTORY_FILE="$ANSIBLE_DIR/inventory/hosts.ini"

<<<<<<< HEAD
echo -e "\n${YELLOW}=== 1. Проверка окружения ===${NC}"

=======
# Преобразование путей для WSL
WSL_ANSIBLE_DIR=$(echo "$ANSIBLE_DIR" | sed 's/C:/\/mnt\/c/' | sed 's/\\/\//g')
WSL_INVENTORY_FILE="$WSL_ANSIBLE_DIR/inventory/hosts.ini"

echo -e "\n${YELLOW}=== 1. Проверка окружения ===${NC}"

# Проверка YC CLI
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
if ! command -v yc &> /dev/null; then
    echo -e "${RED}ОШИБКА: Yandex Cloud CLI не установлен${NC}"
    exit 1
fi
<<<<<<< HEAD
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
=======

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
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

echo -e "\n${YELLOW}=== 3. Запуск Terraform ===${NC}"
cd "$TERRAFORM_DIR"
<<<<<<< HEAD
terraform init
terraform apply -auto-approve

echo -e "\n${YELLOW}=== 4. Получение IP-адресов ===${NC}"
WEB_IP=$(terraform output -raw web_ip 2>/dev/null || echo "")
DB_IP=$(terraform output -raw db_ip 2>/dev/null || echo "")

if [ -z "$WEB_IP" ] || [ -z "$DB_IP" ]; then
=======

echo "terraform init..."
terraform init -quiet

echo "terraform apply..."
terraform apply -auto-approve

echo -e "\n${YELLOW}=== 4. Получение IP-адресов ===${NC}"
WEB_IP=$(terraform output -json 2>/dev/null | jq -r '.web_ip.value')
DB_IP=$(terraform output -json 2>/dev/null | jq -r '.db_ip.value')

if [ -z "$WEB_IP" ] || [ -z "$DB_IP" ] || [ "$WEB_IP" = "null" ] || [ "$DB_IP" = "null" ]; then
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
    echo -e "${RED}ОШИБКА: Не удалось получить IP-адреса${NC}"
    exit 1
fi

echo -e "Веб-сервер: ${GREEN}$WEB_IP${NC}"
echo -e "Сервер БД: ${GREEN}$DB_IP${NC}"

<<<<<<< HEAD
echo -e "\n${YELLOW}=== 5. Генерация инвентаря ===${NC}"
=======
echo -e "\n${YELLOW}=== 5. Генерация инвентаря Ansible ===${NC}"
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
mkdir -p "$ANSIBLE_DIR/inventory"

cat > "$INVENTORY_FILE" << EOF
[web-server]
<<<<<<< HEAD
$WEB_IP ansible_user=ubuntu ansible_ssh_private_key_file=$SSH_KEY_PATH

[db-server]
$DB_IP ansible_user=ubuntu ansible_ssh_private_key_file=$SSH_KEY_PATH
=======
$WEB_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/yc-iac

[db-server]
$DB_IP ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/yc-iac
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618

[all:vars]
ansible_python_interpreter=/usr/bin/python3
EOF

<<<<<<< HEAD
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
=======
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
>>>>>>> eef3eafb6941f8e306e7c2f669bd69fd12d13618
    exit 1
fi