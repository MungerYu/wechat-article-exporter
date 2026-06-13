# wechat-article-exporter 文档索引

这次整理后的文档分成两部分：一部分讲“这个项目到底怎么工作”，另一部分讲“怎么最快跑起来并部署出去”。

## 文档导航

- [`项目深度分析.md`](./项目深度分析.md)
  - 适合读代码、做二开、排查架构问题
- [`运行与部署指南.md`](./运行与部署指南.md)
  - 适合本地启动、Docker 运行、部署到自己的服务器

## 快速入口

### 本地开发

```bash
./scripts/local-dev.sh
```

### 本地 Docker

```bash
./scripts/local-docker.sh
```

### 部署到服务器

```bash
./scripts/deploy-server.sh root@your-server /opt/wechat-article-exporter
```

## 这份仓库现在多了什么

- `docker-compose.yml`
  - 统一本地容器运行和服务器部署的编排
- `scripts/local-dev.sh`
  - 本地一键开发启动
- `scripts/local-docker.sh`
  - 本地一键 Docker 运行
- `scripts/deploy-server.sh`
  - 一键发布到自己的 Linux 服务器
- `deploy/server.env.example`
  - 生产部署环境变量模板

## 建议阅读顺序

如果你第一次接手这个项目，建议按这个顺序看：

1. 先读 [`项目深度分析.md`](./项目深度分析.md)
2. 再读 [`运行与部署指南.md`](./运行与部署指南.md)
3. 最后根据你的目标直接执行对应脚本
