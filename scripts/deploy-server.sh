#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

REMOTE_TARGET="${1:-}"
REMOTE_DIR="${2:-/opt/wechat-article-exporter}"

if [ -z "$REMOTE_TARGET" ]; then
  echo "用法: ./scripts/deploy-server.sh <user@server> [remote_dir]"
  exit 1
fi

for command_name in ssh tar; do
  if ! command -v "$command_name" >/dev/null 2>&1; then
    echo "缺少命令: $command_name"
    exit 1
  fi
done

if [ ! -f .env.production ]; then
  cp deploy/server.env.example .env.production
  echo "已根据 deploy/server.env.example 创建 .env.production。"
fi

echo "准备部署到 $REMOTE_TARGET:$REMOTE_DIR"

ssh "$REMOTE_TARGET" "mkdir -p '$REMOTE_DIR' '$REMOTE_DIR/.data/kv' && chmod 0777 '$REMOTE_DIR/.data' '$REMOTE_DIR/.data/kv' 2>/dev/null || true && find '$REMOTE_DIR' -mindepth 1 -maxdepth 1 ! -name '.data' -exec rm -rf {} +"

tar \
  --exclude='.git' \
  --exclude='.env' \
  --exclude='node_modules' \
  --exclude='.nuxt' \
  --exclude='.output' \
  --exclude='dist' \
  --exclude='.data' \
  --exclude='.DS_Store' \
  --exclude='.idea' \
  --exclude='*.log' \
  -czf - \
  -C "$ROOT_DIR" \
  . | ssh "$REMOTE_TARGET" "tar -xzf - -C '$REMOTE_DIR'"

ssh "$REMOTE_TARGET" "REMOTE_DIR='$REMOTE_DIR' bash -s" <<'EOF'
set -euo pipefail

cd "$REMOTE_DIR"
mkdir -p .data/kv
chmod 0777 .data .data/kv 2>/dev/null || true

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  COMPOSE_CMD='docker compose'
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE_CMD='docker-compose'
else
  echo '目标服务器未安装 Docker Compose。'
  exit 1
fi

echo "使用命令: $COMPOSE_CMD"
sh -c "$COMPOSE_CMD --env-file .env.production up -d --build"
sh -c "$COMPOSE_CMD ps"
EOF

echo "部署完成。"
