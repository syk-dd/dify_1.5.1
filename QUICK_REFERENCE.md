# Dify 部署快速参考

## 🚀 快速开始(推荐)

### 使用一键部署脚本

1. SSH 登录到您的云服务器
2. 下载并运行部署脚本:

```bash
# 下载脚本
wget https://raw.githubusercontent.com/langgenius/dify/main/deploy-dify.sh -O deploy-dify.sh

# 或者如果您有这个文件,直接上传到服务器

# 给脚本执行权限
chmod +x deploy-dify.sh

# 运行脚本
sudo bash deploy-dify.sh
```

### 或者手动部署

参考 [DEPLOYMENT_GUIDE.md](DEPLOYMENT_GUIDE.md) 进行手动部署。

## 📋 部署检查清单

- [ ] 云服务器: Ubuntu 22.04, 2核4GB
- [ ] 已安装 Docker 和 Docker Compose
- [ ] 已克隆 Dify 仓库
- [ ] 已配置环境变量
- [ ] 已启动 Docker Compose
- [ ] 安全组已开放 80 端口
- [ ] 可通过浏览器访问 http://your_server_ip

## 🔧 常用管理命令

```bash
# 进入 Dify docker 目录
cd ~/dify/docker

# 查看服务状态
docker compose ps

# 查看实时日志
docker compose logs -f

# 查看特定服务日志
docker compose logs -f api
docker compose logs -f web

# 停止服务
docker compose down

# 启动服务
docker compose up -d

# 重启服务
docker compose restart

# 更新 Dify
cd ~/dify
git pull
cd docker
docker compose pull
docker compose up -d
```

## 📁 重要目录

- `~/dify/docker` - Docker 部署目录
- `~/dify/docker/volumes` - 数据持久化目录(重要!)
  - `volumes/app/storage` - 用户上传的文件
  - `volumes/db/data` - PostgreSQL 数据库
  - `volumes/weaviate` - 向量数据库(如果使用 weaviate)

## 🔒 安全建议

1. **修改默认密钥** - 在 `.env` 文件中修改 `SECRET_KEY`
2. **设置强密码** - 首次登录时设置强管理员密码
3. **配置防火墙** - 限制可访问的 IP 地址
4. **启用 HTTPS** - 生产环境建议使用 HTTPS
5. **定期备份** - 定期备份 `volumes` 目录
6. **及时更新** - 定期更新 Dify 和 Docker 镜像

## 🐛 常见问题

### 问题: 无法访问 Dify

**解决方案**:
1. 检查安全组是否开放 80 端口
2. 检查防火墙状态: `sudo ufw status`
3. 检查服务状态: `cd ~/dify/docker && docker compose ps`
4. 查看日志: `docker compose logs`

### 问题: 内存不足

**解决方案**:
- 如果服务器只有 4GB 内存,考虑:
  - 使用 qdrant 替代 weaviate 作为向量数据库
  - 调整 Docker 资源限制
  - 升级服务器配置

### 问题: Docker 命令需要 sudo

**解决方案**:
- 重新登录服务器,使 docker 用户组生效
- 或使用 sudo 运行 docker 命令

## 📚 更多资源

- [Dify 官方文档](https://docs.dify.ai)
- [Dify GitHub 仓库](https://github.com/langgenius/dify)
- [Dify Discord 社区](https://discord.gg/FngNHpbcY7)

## 🎯 下一步

部署成功后:
1. 访问 http://your_server_ip
2. 创建管理员账号
3. 配置模型提供商(OpenAI、Azure OpenAI 等)
4. 创建您的第一个 AI 应用!

祝您使用 Dify 愉快! 🎉
