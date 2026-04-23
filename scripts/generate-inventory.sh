#!/bin/bash

# Generate Ansible inventory from Terraform outputs

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_DIR/terraform"

MONGODB_1_PUBLIC=$(terraform output -raw mongodb_1_public_ip)
MONGODB_1_PRIVATE=$(terraform output -raw mongodb_1_private_ip)
MONGODB_2_PUBLIC=$(terraform output -raw mongodb_2_public_ip)
MONGODB_2_PRIVATE=$(terraform output -raw mongodb_2_private_ip)
MONGODB_3_PUBLIC=$(terraform output -raw mongodb_3_public_ip)
MONGODB_3_PRIVATE=$(terraform output -raw mongodb_3_private_ip)

cat > "$PROJECT_DIR/ansible/inventory.ini" << EOF
[mongodb]
mongodb-1 ansible_host=${MONGODB_1_PUBLIC} private_ip=${MONGODB_1_PRIVATE} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
mongodb-2 ansible_host=${MONGODB_2_PUBLIC} private_ip=${MONGODB_2_PRIVATE} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
mongodb-3 ansible_host=${MONGODB_3_PUBLIC} private_ip=${MONGODB_3_PRIVATE} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519

[mongodb_primary]
mongodb-1 ansible_host=${MONGODB_1_PUBLIC} private_ip=${MONGODB_1_PRIVATE} ansible_user=ubuntu ansible_ssh_private_key_file=~/.ssh/id_ed25519
EOF

echo "Inventory generated at ansible/inventory.ini"
echo ""
echo "MongoDB Node 1: ${MONGODB_1_PUBLIC} (${MONGODB_1_PRIVATE})"
echo "MongoDB Node 2: ${MONGODB_2_PUBLIC} (${MONGODB_2_PRIVATE})"
echo "MongoDB Node 3: ${MONGODB_3_PUBLIC} (${MONGODB_3_PRIVATE})"
