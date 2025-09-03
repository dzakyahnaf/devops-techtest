#!/bin/bash
# =========================================================
# Script : rollback_laravel.sh
# Tujuan : Rollback deployment Laravel Starter
# Author : Dzaky belajar DevOps 😊
# =========================================================

APP_DIR="/var/www/laravel-starter"
NGINX_CONF="/etc/nginx/sites-available/laravel-starter"
DB_NAME="laravel_db"
DB_USER="laravel_user"

echo "[INFO] Stop Nginx & PHP-FPM sementara..."
sudo systemctl stop nginx
sudo systemctl stop php8.2-fpm

# --- Hapus project Laravel ---
if [ -d "$APP_DIR" ]; then
    echo "[INFO] Hapus folder project $APP_DIR ..."
    sudo rm -rf $APP_DIR
else
    echo "[INFO] Project Laravel tidak ditemukan, skip..."
fi

# --- Hapus Nginx config ---
if [ -f "$NGINX_CONF" ]; then
    echo "[INFO] Hapus konfigurasi Nginx..."
    sudo rm -f $NGINX_CONF
    sudo rm -f /etc/nginx/sites-enabled/laravel-starter
else
    echo "[INFO] Konfigurasi Nginx tidak ditemukan, skip..."
fi

# --- Hapus Database + User ---
echo "[INFO] Drop database & user MariaDB..."
sudo mysql -u root <<MYSQL_SCRIPT
DROP DATABASE IF EXISTS $DB_NAME;
DROP USER IF EXISTS '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
MYSQL_SCRIPT

# --- Restart service ---
echo "[INFO] Restart service..."
sudo systemctl start php8.2-fpm
sudo systemctl start nginx

echo "============================================="
echo "[DONE] Rollback Laravel Starter selesai ✅"
echo "============================================="