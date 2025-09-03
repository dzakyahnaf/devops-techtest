#!/bin/bash

# =========================================================
# Script : setup_devops.sh
# Tujuan : Setup environment untuk Laravel App
# OS     : Ubuntu 22.04 / 24.04 LTS
# Author : Dzaky belajar DevOps 😊
# =========================================================

# --- Update & Upgrade ---
echo "[INFO] Update & upgrade packages..."
sudo apt update -y && sudo apt upgrade -y

# --- Set timezone Asia/Jakarta ---
echo "[INFO] Set timezone Asia/Jakarta..."
sudo timedatectl set-timezone Asia/Jakarta

# --- Install dependencies ---
echo "[INFO] Install basic tools..."
sudo apt install -y git curl zip unzip software-properties-common ca-certificates lsb-release apt-transport-https gnupg

# --- Install PHP 8.1 & extensions ---
echo "[INFO] Install PHP 8.1..."
sudo add-apt-repository ppa:ondrej/php -y
sudo apt update -y
sudo apt install -y php8.1 php8.1-cli php8.1-common php8.1-mysql php8.1-xml php8.1-mbstring php8.1-curl php8.1-zip php8.1-bcmath

# --- Install Nginx 1.21 (from official repo) ---
echo "[INFO] Install Nginx 1.21..."
curl -fsSL https://nginx.org/keys/nginx_signing.key | sudo gpg --dearmor -o /usr/share/keyrings/nginx-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] http://nginx.org/packages/ubuntu $(lsb_release -cs) nginx" | sudo tee /etc/apt/sources.list.d/nginx.list
sudo apt update -y
sudo apt install -y nginx=1.21.*

# --- Prevent Nginx from upgrading ---
sudo apt-mark hold nginx

# --- Install MariaDB 10 ---
echo "[INFO] Install MariaDB 10..."
sudo apt install -y mariadb-server mariadb-client

# --- Install Composer 2.2 ---
echo "[INFO] Install Composer 2.2..."
EXPECTED_CHECKSUM="$(php -r 'copy("https://composer.github.io/installer.sig", "php://stdout");')"
php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
php -r "if (hash_file('sha384', 'composer-setup.php') === '$EXPECTED_CHECKSUM') { echo '[OK] Installer verified'; } else { echo '[ERROR] Installer corrupt'; unlink('composer-setup.php'); } echo PHP_EOL;"
php composer-setup.php --version=2.2.0
sudo mv composer.phar /usr/local/bin/composer
rm composer-setup.php

# --- Install Node.js 16.x & NPM ---
echo "[INFO] Install Node.js 16.x..."
curl -fsSL https://deb.nodesource.com/setup_16.x | sudo -E bash -
sudo apt install -y nodejs

# --- Install Docker ---
echo "[INFO] Install Docker..."
sudo apt install -y docker.io
sudo systemctl enable docker
sudo systemctl start docker
sudo usermod -aG docker $USER

# --- Enable & Start services ---
echo "[INFO] Enable & start services..."
sudo systemctl enable nginx
sudo systemctl enable mariadb
sudo systemctl start nginx
sudo systemctl start mariadb

echo "============================================="
echo "[DONE] Setup selesai 🎉"
echo "Versi yang terpasang:"
php -v | head -n 1
nginx -v
mysql --version
composer --version
node -v
npm -v
docker --version
echo "============================================="