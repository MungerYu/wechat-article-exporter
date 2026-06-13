#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v docker >/dev/null 2>&1; then
  echo "未检测到 Docker，请先安装 Docker。"
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "未检测到 docker compose 插件，请先安装 Docker Compose v2。"
  exit 1
fi

if [ ! -f .env.production ]; then
  cp deploy/server.env.example .env.production
  echo "已根据 deploy/server.env.example 创建 .env.production。"
fi

mkdir -p .data/kv
chmod 0777 .data .data/kv 2>/dev/null || true

echo "容器启动中，默认访问地址为 http://localhost:${APP_PORT:-3000}"
exec docker compose --env-file .env.production up --build
