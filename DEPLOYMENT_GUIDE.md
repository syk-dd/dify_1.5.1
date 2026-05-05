# Dify 云服务器部署指南

本指南将帮助您在 Ubuntu 22.04 云服务器上使用 Docker Compose 部署 Dify。

## 前置条件

- 云服务器: Ubuntu 22.04, 2核 CPU, 4GB 内存
- 服务器 root 或 sudo 权限
- 服务器可访问互联网

## 部署步骤

### 1. 安装 Docker 和 Docker Compose

SSH 登录到您的云服务器,然后执行以下命令:

```bash
# 更新系统包
sudo apt update && sudo apt upgrade -y

# 安装必要的依赖
sudo apt install -y ca-certificates curl gnupg lsb-release

# 添加 Docker 官方 GPG 密钥
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# 设置 Docker 仓库
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# 安装 Docker Engine 和 Docker Compose
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 启动 Docker 服务并设置开机自启
sudo systemctl start docker
sudo systemctl enable docker

# 将当前用户添加到 docker 组(避免每次使用 sudo)
sudo usermod -aG docker $USER

# 验证安装
docker --version
docker compose version
```

**注意**: 执行 `usermod` 后,您需要注销并重新登录才能生效。

### 2. 克隆 Dify 仓库

```bash
# 切换到合适的目录
cd ~

# 克隆 Dify 仓库
git clone https://github.com/langgenius/dify.git

# 进入 docker 目录
cd dify/docker
```

### 3. 配置环境变量

```bash
# 复制环境变量示例文件
cp .env.example .env

# 编辑环境变量文件(可选,根据需要修改)
nano .env
```

**重要配置项**:

- `SECRET_KEY`: 请修改为一个强密钥
- `INIT_PASSWORD`: 设置初始管理员密码
- `CONSOLE_API_URL` 和 `CONSOLE_WEB_URL`: 如果使用 IP 访问,可以留空
- `VECTOR_STORE`: 默认为 weaviate,可以根据需要修改

**对于使用 IP 访问的配置**:
```bash
# 您的服务器公网 IP(请替换为实际 IP)
YOUR_SERVER_IP="your_server_public_ip"

# 修改必要的配置
sed -i "s|CONSOLE_API_URL=|CONSOLE_API_URL=http://$YOUR_SERVER_IP|g" .env
sed -i "s|CONSOLE_WEB_URL=|CONSOLE_WEB_URL=http://$YOUR_SERVER_IP|g" .env
sed -i "s|SERVICE_API_URL=|SERVICE_API_URL=http://$YOUR_SERVER_IP|g" .env
sed -i "s|APP_API_URL=|APP_API_URL=http://$YOUR_SERVER_IP|g" .env
sed -i "s|APP_WEB_URL=|APP_WEB_URL=http://$YOUR_SERVER_IP|g" .env
sed -i "s|FILES_URL=|FILES_URL=http://$YOUR_SERVER_IP|g" .env
```

### 4. 启动 Docker Compose

```bash
# 在 dify/docker 目录下
docker compose up -d

# 查看服务状态
docker compose ps

# 查看日志(可选)
docker compose logs -f
```

首次启动可能需要 5-10 分钟,因为需要拉取 Docker 镜像并初始化数据库。

### 5. 验证部署

打开浏览器,访问:
```
http://your_server_public_ip
```

您应该能看到 Dify 的登录页面。

### 6. 配置防火墙/安全组

确保您的云服务器安全组或防火墙允许以下端口:
- 80 (HTTP)
- 443 (HTTPS, 如需要)

**UFW 防火墙配置** (如果使用 UFW):
```bash
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw reload
```

**云服务商安全组配置**:
- AWS: 配置入站规则允许 80 端口
- 阿里云: 配置安全组规则
- 腾讯云: 配置安全组规则

## 常用命令

### 查看服务状态
```bash
cd ~/dify/docker
docker compose ps
```

### 查看日志
```bash
# 查看所有服务日志
docker compose logs -f

# 查看特定服务日志
docker compose logs -f api
docker compose logs -f web
```

### 停止服务
```bash
docker compose down
```

### 启动服务
```bash
docker compose up -d
```

### 更新 Dify
```bash
# 拉取最新代码
cd ~/dify
git pull

# 更新并重启服务
cd docker
docker compose pull
docker compose up -d
```

## 数据持久化

所有数据都存储在 `~/dify/docker/volumes` 目录下,包括:
- 数据库数据
- 上传的文件
- 向量数据库数据

建议定期备份此目录。

## 故障排查

### 服务无法启动
```bash
# 检查日志
docker compose logs

# 检查 Docker 资源
docker system df
```

### 内存不足
如果服务器内存为 4GB,可能需要调整 Docker 资源限制或使用更小的向量数据库(如 qdrant 而非 weaviate)。

### 端口冲突
如果 80 端口被占用,可以修改 `docker-compose.yaml` 中的端口映射。

## 下一步

1. 登录 Dify 控制台
2. 配置模型提供商(OpenAI、Azure OpenAI 等)
3. 创建您的第一个应用

## 安全建议

1. 修改默认的 `SECRET_KEY` 和密码
2. 考虑启用 HTTPS
3. 定期更新 Dify 和 Docker 镜像
4. 配置防火墙限制访问 IP

## 获取帮助

- Dify 文档: https://docs.dify.ai
- GitHub Issues: https://github.com/langgenius/dify/issues
- Discord 社区: https://discord.gg/FngNHpbcY7
