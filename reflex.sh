#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# reflex.sh — 启动 Reflex 应用
# 用法:
#   bash reflex.sh            # 默认端口 8000
#   bash reflex.sh 3000       # 指定端口
# ═══════════════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_PYTHON="$SCRIPT_DIR/.venv/Scripts/python.exe"

if [ ! -f "$VENV_PYTHON" ]; then
    echo "虚拟环境不存在，请先运行: bash setup.sh"
    exit 1
fi

export PYTHONPATH="$SCRIPT_DIR/oaepp;$SCRIPT_DIR"
PORT="${1:-8000}"

echo "=========================================="
echo "  OA-EPP Reflex 应用"
echo "  http://localhost:$PORT"
echo "=========================================="
echo "  按 Ctrl+C 停止"
echo ""

cd "$SCRIPT_DIR/oaepp"
"$VENV_PYTHON" -m reflex run --backend-port "$PORT"
