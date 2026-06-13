#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! command -v node >/dev/null 2>&1; then
  echo "未检测到 Node.js，请先安装 Node.js 22 或更高版本。"
  exit 1
fi

NODE_VERSION="$(node -v)"
NODE_MAJOR="${NODE_VERSION#v}"
NODE_MAJOR="${NODE_MAJOR%%.*}"
if [ "$NODE_MAJOR" -lt 22 ]; then
  echo "当前 Node.js 版本为 $NODE_VERSION，需要 22 或更高版本。"
  exit 1
fi

if ! command -v corepack >/dev/null 2>&1; then
  echo "未检测到 corepack，请确认当前 Node.js 发行版已包含 corepack。"
  exit 1
fi

if [ ! -f .env ]; then
  cp .env.example .env
  echo "已根据 .env.example 创建 .env，可按需补充环境变量。"
fi

mkdir -p .data/kv

corepack enable
corepack prepare yarn@1.22.22 --activate
yarn install --frozen-lockfile

echo "开发服务器启动中，默认访问地址为 http://localhost:3000"
exec yarn dev
