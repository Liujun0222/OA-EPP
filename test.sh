#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# test.sh — 运行测试
# 用法:
#   bash test.sh              # 全部测试
#   bash test.sh 021          # F-S-021 版本功能测试
#   bash test.sh -k login     # 按关键字筛选
# ═══════════════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_PYTHON="$SCRIPT_DIR/.venv/Scripts/python.exe"

# 检查虚拟环境
if [ ! -f "$VENV_PYTHON" ]; then
    echo "虚拟环境不存在，请先运行: bash setup.sh"
    exit 1
fi

export PYTHONPATH="$SCRIPT_DIR/oaepp;$SCRIPT_DIR/backend;$SCRIPT_DIR"

echo "=========================================="
echo "  OA-EPP 测试"
echo "=========================================="

cd "$SCRIPT_DIR"

# 参数解析
FEATURE="$1"
if [ -z "$FEATURE" ]; then
    # 默认：全部测试
    echo "运行: 全部测试"
    echo ""
    "$VENV_PYTHON" -m pytest tests/reflex/ -v --tb=short --color=yes 2>&1
elif [ "$FEATURE" = "021" ] || [ "$FEATURE" = "versions" ]; then
    echo "运行: F-S-021 版本功能测试"
    echo ""
    "$VENV_PYTHON" -m pytest tests/reflex/test_F_S_021_versions.py -v --tb=short --color=yes 2>&1
elif [ "${FEATURE:0:1}" = "-" ]; then
    # 透传给 pytest（如 -k, -x, --lf）
    echo "运行: pytest $*"
    echo ""
    "$VENV_PYTHON" -m pytest tests/reflex/ "$@" --color=yes 2>&1
else
    # 按编号匹配
    MATCH="tests/reflex/test_F_S_${FEATURE}_*.py"
    if ls $MATCH 1>/dev/null 2>&1; then
        echo "运行: $MATCH"
        echo ""
        "$VENV_PYTHON" -m pytest "$MATCH" -v --tb=short --color=yes 2>&1
    else
        echo "未找到匹配的测试: $FEATURE"
        echo "可用编号: 001 002 003 004 010 011 012 020 021 022 030 031 032 040 041 050 051 052 053 054"
        exit 1
    fi
fi

EXIT_CODE=$?
echo ""
echo "=========================================="
if [ $EXIT_CODE -eq 0 ]; then
    echo "  ✅ 测试全部通过"
else
    echo "  ❌ 存在测试失败 (exit: $EXIT_CODE)"
fi
echo "=========================================="
exit $EXIT_CODE
