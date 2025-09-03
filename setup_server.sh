#!/bin/bash
# Automasi Setup Server Environment
# Requirement: Timezone Asia/Jakarta, Git, Curl, ZIP, Python3, PIP, Docker

set -e

echo "[1/6] Set timezone Asia/Jakarta..."
sudo timedatectl set-timezone Asia/Jakarta

echo "[2/6] Update & upgrade system..."
sudo apt update && sudo apt upgrade -y

echo "[3/6] Install Git, Curl, Zip, Python3 & Python3-pip..."
sudo apt install -y git curl zip python3 python3-pip

echo "[4/6] Install Docker..."
sudo apt install -y ca-certificates gnupg lsb-release

# Tambahkan Docker repo resmi
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "[5/6] Enable & start Docker..."
sudo systemctl enable docker
sudo systemctl start docker

echo "[6/6] Add current user to docker group..."
sudo usermod -aG docker $USER

echo "✅ Setup selesai. Logout & login kembali agar group docker aktif."