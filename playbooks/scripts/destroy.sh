#!/bin/bash
set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${RED}========================================${NC}"
echo -e "${RED}  УДАЛЕНИЕ ИНФРАСТРУКТУРЫ${NC}"
echo -e "${RED}========================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
TERRAFORM_DIR="$PROJECT_DIR/terraform"

echo -e "\n${YELLOW}=== Авторизация Terraform ===${NC}"
export YC_TOKEN=$(yc iam create-token --profile default)
export YC_CLOUD_ID=$(yc config get cloud-id)
export YC_FOLDER_ID=$(yc config get folder-id)

echo -e "\n${YELLOW}=== Удаление виртуальных машин и сети ===${NC}"
cd "$TERRAFORM_DIR"
terraform destroy -auto-approve

echo -e "\n${YELLOW}=== Очистка файлов инвентаря ===${NC}"
rm -f "$PROJECT_DIR/ansible/inventory/hosts.ini"

echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}  ИНФРАСТРУКТУРА УДАЛЕНА${NC}"
echo -e "${GREEN}========================================${NC}"