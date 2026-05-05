#!/bin/bash

# Dify 一键部署脚本
# 适用于 Ubuntu 22.04

set -e

echo "========================================="
echo "       Dify 一键部署脚本"
echo "========================================="
echo ""

# 检查是否为 root 用户
if [ "$EUID" -ne 0 ]; then 
    echo "请使用 sudo 或 root 用户运行此脚本"
    echo "使用方式: sudo bash $0"
    exit 1
fi

# 获取服务器 IP
echo "正在获取服务器公网 IP..."
SERVER_IP=$(curl -s ifconfig.me || curl -s ipinfo.io/ip || echo "")
if [ -z "$SERVER_IP" ]; then
    read -p "无法自动获取服务器 IP,请手动输入您的服务器公网 IP: " SERVER_IP
fi
echo "服务器 IP: $SERVER_IP"
echo ""

# 步骤 1: 安装 Docker 和 Docker Compose
echo "步骤 1: 安装 Docker 和 Docker Compose..."
echo "----------------------------------------"

# 更新系统
apt update && apt upgrade -y

# 安装依赖
apt install -y ca-certificates curl gnupg lsb-release

# 添加 Docker GPG 密钥
mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 添加 Docker 仓库
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# 安装 Docker
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 启动 Docker
systemctl start docker
systemctl enable docker

# 将当前用户添加到 docker 组
CURRENT_USER=${SUDO_USER:-$USER}
usermod -aG docker $CURRENT_USER

echo "Docker 安装完成!"
echo ""

# 步骤 2: 克隆 Dify 仓库
echo "步骤 2: 克隆 Dify 仓库..."
echo "----------------------------------------"
cd /home/$CURRENT_USER
if [ -d "dify" ]; then
    echo "dify 目录已存在,正在更新..."
    cd dify
    git pull
else
    git clone https://github.com/langgenius/dify.git
    cd dify
fi
cd docker

echo "Dify 仓库已准备好!"
echo ""

# 步骤 3: 配置环境变量
echo "步骤 3: 配置环境变量..."
echo "----------------------------------------"
if [ ! -f ".env" ]; then
    cp .env.example .env
fi

# 生成随机密钥
RANDOM_SECRET=$(openssl rand -base64 42)

# 更新 .env 文件
sed -i "s|SECRET_KEY=sk-9f73s3ljTXVcMT3Blb3ljTqtsKiGHXVcMT3BlbkFJLK7U|SECRET_KEY=$RANDOM_SECRET|g" .env
sed -i "s|CONSOLE_API_URL=|CONSOLE_API_URL=http://$SERVER_IP|g" .env
sed -i "s|CONSOLE_WEB_URL=|CONSOLE_WEB_URL=http://$SERVER_IP|g" .env
sed -i "s|SERVICE_API_URL=|SERVICE_API_URL=http://$SERVER_IP|g" .env
sed -i "s|APP_API_URL=|APP_API_URL=http://$SERVER_IP|g" .env
sed -i "s|APP_WEB_URL=|APP_WEB_URL=http://$SERVER_IP|g" .env
sed -i "s|FILES_URL=|FILES_URL=http://$SERVER_IP|g" .env

# 设置文件权限
chown -R $CURRENT_USER:$CURRENT_USER /home/$CURRENT_USER/dify

echo "环境变量配置完成!"
echo ""

# 步骤 4: 启动 Dify
echo "步骤 4: 启动 Dify 服务..."
echo "----------------------------------------"
echo "正在拉取 Docker 镜像并启动服务,这可能需要 5-10 分钟..."
echo ""

docker compose up -d

echo ""
echo "========================================="
echo "       部署完成!"
echo "========================================="
echo ""
echo "访问地址: http://$SERVER_IP"
echo ""
echo "重要提示:"
echo "1. 请确保云服务器安全组已开放 80 端口"
echo "2. 首次访问时,请设置管理员账号和密码"
echo "3. 部署日志: cd /home/$CURRENT_USER/dify/docker && docker compose logs -f"
echo "4. 请重新登录以使 docker 用户组生效,或使用 sudo 运行 docker 命令"
echo ""
echo "下一步: 请登录 Dify 控制台,配置您的模型提供商!"
echo ""
