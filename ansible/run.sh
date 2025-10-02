#!/bin/bash
set -e

# Корінь проекту (де лежить Vagrantfile і .vagrant)
PROJECT_DIR="$(cd .. && pwd)"

# Папка у WSL для тимчасових ключів
WSL_KEYS_DIR="$HOME/vagrant_keys"
mkdir -p "$WSL_KEYS_DIR"

# Шляхи до приватних ключів у Windows FS
NGINX_KEY_WIN="$PROJECT_DIR/.vagrant/machines/nginx/virtualbox/private_key"
JENKINS_KEY_WIN="$PROJECT_DIR/.vagrant/machines/jenkins/virtualbox/private_key"

# Тимчасові ключі у WSL FS
NGINX_KEY_WSL="$WSL_KEYS_DIR/nginx_key"
JENKINS_KEY_WSL="$WSL_KEYS_DIR/jenkins_key"

# Копіюємо ключі у WSL FS
cp "$NGINX_KEY_WIN" "$NGINX_KEY_WSL"
cp "$JENKINS_KEY_WIN" "$JENKINS_KEY_WSL"

# Встановлюємо права 600
chmod 600 "$NGINX_KEY_WSL"
chmod 600 "$JENKINS_KEY_WSL"

# Генеруємо hosts.ini
HOSTS_FILE="$WSL_KEYS_DIR/hosts.ini"
cat > "$HOSTS_FILE" <<EOF
[nginx]
192.168.56.101 ansible_user=vagrant ansible_ssh_private_key_file=$NGINX_KEY_WSL

[jenkins]
192.168.56.102 ansible_user=vagrant ansible_ssh_private_key_file=$JENKINS_KEY_WSL
EOF

echo "✅ hosts.ini згенеровано та ключі готові"

# Перевірка доступності серверів
echo "▶ Перевіряємо доступність серверів..."
ansible all -i "$HOSTS_FILE" -m ping

# Визначаємо, що запускати: nginx, jenkins, або обидва
ROLE="$1"
if [[ "$ROLE" == "nginx" ]]; then
    TAG="nginx"
elif [[ "$ROLE" == "jenkins" ]]; then
    TAG="jenkins"
else
    TAG="all"
fi

# Запуск плейбука з тегами
echo "▶ Запускаємо Ansible для: $ROLE..."
if [[ "$TAG" == "all" ]]; then
    ansible-playbook -i "$HOSTS_FILE" site.yml
else
    ansible-playbook -i "$HOSTS_FILE" site.yml --tags "$TAG"
fi

# Очищення тимчасових ключів і hosts.ini
rm -f "$NGINX_KEY_WSL" "$JENKINS_KEY_WSL" "$HOSTS_FILE"
echo "🗑 Тимчасові ключі та hosts.ini видалено"
