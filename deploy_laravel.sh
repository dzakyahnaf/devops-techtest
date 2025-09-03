#!/bin/bash
# =========================================================
# Script : deploy_laravel.sh
# Tujuan : Deploy Laravel Starter App (PHP 8.1, Nginx, MariaDB)
# OS     : Ubuntu 22.04 / 24.04 LTS
# Author : Dzaky belajar DevOps 😊
# =========================================================

APP_DIR="/var/www/laravel-starter"
DB_NAME="laravel_starter"
DB_USER="laravel_user"
DB_PASS="password123"

echo "[INFO] Clone Laravel Starter..."
sudo rm -rf $APP_DIR
sudo git clone https://github.com/nasirkhan/laravel-starter.git $APP_DIR

echo "[INFO] Set ownership & permissions..."
sudo chown -R www-data:www-data $APP_DIR
sudo chmod -R 775 $APP_DIR/storage $APP_DIR/bootstrap/cache

echo "[INFO] Install Composer dependencies..."
cd $APP_DIR
composer install --no-interaction --prefer-dist --optimize-autoloader

echo "[INFO] Install Node.js dependencies & build assets..."
npm install
npm run build

echo "[INFO] Setup environment (.env)..."
cp .env.example .env
php artisan key:generate

echo "[INFO] Setup MariaDB database & user..."
sudo mysql -u root -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME};"
sudo mysql -u root -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'localhost' IDENTIFIED BY '${DB_PASS}';"
sudo mysql -u root -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'localhost';"
sudo mysql -u root -e "FLUSH PRIVILEGES;"

# Update DB config in .env
sed -i "s/DB_DATABASE=.*/DB_DATABASE=${DB_NAME}/" .env
sed -i "s/DB_USERNAME=.*/DB_USERNAME=${DB_USER}/" .env
sed -i "s/DB_PASSWORD=.*/DB_PASSWORD=${DB_PASS}/" .env

echo "[INFO] Run migration & seed..."
php artisan migrate --seed --force

echo "[INFO] Configure Nginx for Laravel..."
NGINX_CONF="/etc/nginx/sites-available/laravel-starter"
sudo tee $NGINX_CONF > /dev/null <<EOF
server {
    listen 80;
    server_name _;

    root $APP_DIR/public;
    index index.php index.html;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php\$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/var/run/php/php8.1-fpm.sock;
        fastcgi_param SCRIPT_FILENAME \$document_root\$fastcgi_script_name;
        include fastcgi_params;
    }

    location ~ /\.ht {
        deny all;
    }
}
EOF

sudo ln -sf $NGINX_CONF /etc/nginx/sites-enabled/
sudo nginx -t && sudo systemctl reload nginx

echo "============================================="
echo "[DONE] Laravel Starter berhasil dideploy 🎉"
echo "Akses aplikasi di: http://<IP_VM>"
echo "============================================="