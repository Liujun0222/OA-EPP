#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# setup.sh — 一键初始化开发环境
# 用法: bash setup.sh
# ═══════════════════════════════════════════════════════════════════════════════
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PYTHON_EXE=""
VENV_DIR="$SCRIPT_DIR/.venv"

echo "=========================================="
echo "  OA-EPP 开发环境初始化"
echo "=========================================="

# ── 1. 查找或安装 Python ─────────────────────────────────────────────
echo ""
echo "[1/5] 检查 Python..."

if [ -f "$VENV_DIR/Scripts/python.exe" ]; then
    PYTHON_EXE="$VENV_DIR/Scripts/python.exe"
    echo "  ✓ 虚拟环境已存在: $VENV_DIR"
else
    # 尝试找到系统 Python
    if command -v python3 &>/dev/null; then
        PY_SYS=$(command -v python3)
    elif command -v python &>/dev/null; then
        PY_SYS=$(command -v python)
    elif [ -f "/c/Users/$USER/AppData/Local/Programs/Python/Python312/python.exe" ]; then
        PY_SYS="/c/Users/$USER/AppData/Local/Programs/Python/Python312/python.exe"
    elif [ -f "C:/Users/$USER/AppData/Local/Programs/Python/Python312/python.exe" ]; then
        PY_SYS="C:/Users/$USER/AppData/Local/Programs/Python/Python312/python.exe"
    else
        echo "  ✗ 未找到 Python，请安装 Python 3.12 后重试"
        echo "    下载: https://www.python.org/downloads/"
        exit 1
    fi
    echo "  ✓ 系统 Python: $($PY_SYS --version 2>&1)"

    # 创建虚拟环境
    echo "  创建虚拟环境..."
    "$PY_SYS" -m venv "$VENV_DIR"
    PYTHON_EXE="$VENV_DIR/Scripts/python.exe"
    echo "  ✓ 虚拟环境已创建"
fi

# ── 2. 升级 pip ─────────────────────────────────────────────────────
echo ""
echo "[2/5] 升级 pip..."
"$PYTHON_EXE" -m pip install --upgrade pip -q
echo "  ✓ pip $("$PYTHON_EXE" -m pip --version | cut -d' ' -f2)"

# ── 3. 安装依赖 ─────────────────────────────────────────────────────
echo ""
echo "[3/5] 安装项目依赖..."
"$PYTHON_EXE" -m pip install -r requirements.txt -q 2>/dev/null || true
"$PYTHON_EXE" -m pip install -r backend/requirements.txt -q 2>/dev/null || true
"$PYTHON_EXE" -m pip install -r oaepp/requirements.txt -q
"$PYTHON_EXE" -m pip install pytest pytest-asyncio -q
echo "  ✓ 依赖安装完成"

# ── 4. 验证关键包 ───────────────────────────────────────────────────
echo ""
echo "[4/5] 验证关键包..."
for pkg in reflex sqlmodel pymysql bcrypt pytest; do
    if "$PYTHON_EXE" -c "import $pkg" 2>/dev/null; then
        echo "  ✓ $pkg"
    else
        echo "  ✗ $pkg 缺失，请手动安装"
    fi
done

# ── 5. 测试数据库连接 ───────────────────────────────────────────────
echo ""
echo "[5/5] 测试数据库连接..."
"$PYTHON_EXE" -c "
import pymysql
try:
    c = pymysql.connect(host='156.239.252.40', port=13306, user='student_dev', password='OaEpp@Dev2026', database='oaepp_dev', charset='utf8mb4', connect_timeout=10)
    c.cursor().execute('SELECT VERSION()')
    ver = c.cursor().fetchone()[0]
    print(f'  ✓ MySQL {ver} 连接成功')
    c.close()
except Exception as e:
    print(f'  ✗ 数据库连接失败: {e}')
"

# ── 完成 ────────────────────────────────────────────────────────────
echo ""
echo "=========================================="
echo "  ✅ 环境初始化完成！"
echo ""
echo "  激活虚拟环境:"
echo "    source .venv/Scripts/activate"
echo ""
echo "  常用命令:"
echo "    bash test.sh        # 运行全部测试"
echo "    bash reflex.sh      # 启动 Reflex 应用"
echo "=========================================="
