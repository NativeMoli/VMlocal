# Скрипт для запуску Ansible через Docker на Windows

# Встановлюємо корінь проекту (де лежить Vagrantfile і .vagrant)
$projectDir = (Resolve-Path "..").Path

# Перевірка існування приватних ключів
$nginxKey = Join-Path $projectDir ".vagrant\machines\nginx\virtualbox\private_key"
$jenkinsKey = Join-Path $projectDir ".vagrant\machines\jenkins\virtualbox\private_key"

if (!(Test-Path $nginxKey)) { Write-Host "Помилка: ключ nginx не знайдено"; exit }
if (!(Test-Path $jenkinsKey)) { Write-Host "Помилка: ключ jenkins не знайдено"; exit }

 # Запуск Docker контейнера з Ansible
 docker run --rm -it `
   -e ANSIBLE_HOST_KEY_CHECKING=False `
   -v "${projectDir}:/ansible:cached" `
   --workdir /ansible/ansible `
   cytopia/ansible `
   sh -c "apk add --no-cache openssh-client && \
           chmod 600 /ansible/.vagrant/machines/nginx/virtualbox/private_key && \
           chmod 600 /ansible/.vagrant/machines/jenkins/virtualbox/private_key && \
           ansible-playbook -i hosts.ini site.yml"
