#!/bin/bash
# ═══════════════════════════════════════════════════════════════════════════════
# db.sh — 数据库连接测试 & 表结构查看
# 用法:
#   bash db.sh                # 测试连接 + 列出表
#   bash db.sh users          # 查看 users 表结构
#   bash db.sh "SELECT * FROM users LIMIT 5"   # 执行 SQL
# ═══════════════════════════════════════════════════════════════════════════════

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VENV_PYTHON="$SCRIPT_DIR/.venv/Scripts/python.exe"

DB_HOST="${DB_HOST:-156.239.252.40}"
DB_PORT="${DB_PORT:-13306}"
DB_USER="${DB_USER:-student_dev}"
DB_PASS="${DB_PASSWORD:-OaEpp@Dev2026}"
DB_NAME="${DB_NAME:-oaepp_dev}"

if [ ! -f "$VENV_PYTHON" ]; then
    echo "虚拟环境不存在，使用系统 Python..."
    PYTHON_EXE="python3"
else
    PYTHON_EXE="$VENV_PYTHON"
fi

query="$1"

if [ -z "$query" ]; then
    echo "=========================================="
    echo "  数据库: $DB_NAME @ $DB_HOST:$DB_PORT"
    echo "=========================================="
    echo ""
    echo "连接测试..."
    "$PYTHON_EXE" -c "
import pymysql
try:
    c = pymysql.connect(host='$DB_HOST', port=$DB_PORT, user='$DB_USER', password='$DB_PASS', database='$DB_NAME', charset='utf8mb4', connect_timeout=10)
    cur = c.cursor()
    cur.execute('SELECT VERSION()')
    ver = cur.fetchone()[0]
    print(f'  MySQL 版本: {ver}')
    cur.execute('SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = \"$DB_NAME\"')
    cnt = cur.fetchone()[0]
    print(f'  数据表数量: {cnt}')
    cur.execute('SHOW TABLES')
    tables = cur.fetchall()
    print()
    print('  数据表列表:')
    for t in tables:
        print(f'    - {t[0]}')
    c.close()
except Exception as e:
    print(f'  连接失败: {e}')
"
elif [ "${query,,}" = "${query}" ] && [[ ! "$query" =~ [[:space:]] ]] && [[ ! "$query" =~ ^SELECT|^INSERT|^UPDATE|^DELETE|^CREATE|^DROP|^ALTER|^SHOW|^DESC ]]; then
    # 参数是表名 → 查看表结构
    echo "查看表结构: $query"
    echo ""
    "$PYTHON_EXE" -c "
import pymysql
c = pymysql.connect(host='$DB_HOST', port=$DB_PORT, user='$DB_USER', password='$DB_PASS', database='$DB_NAME', charset='utf8mb4')
cur = c.cursor()
cur.execute(f'DESCRIBE $query')
print(f'  {\"字段\":<25} {\"类型\":<25} {\"空\":<8} {\"键\":<8} {\"默认值\":<15}')
print('  ' + '-'*80)
for r in cur.fetchall():
    print(f'  {r[0]:<25} {r[1]:<25} {r[2]:<8} {r[3] or \"\":<8} {str(r[4] or \"\"):<15}')
c.close()
"
else
    # 执行 SQL
    echo "执行 SQL: $query"
    echo ""
    "$PYTHON_EXE" -c "
import pymysql
c = pymysql.connect(host='$DB_HOST', port=$DB_PORT, user='$DB_USER', password='$DB_PASS', database='$DB_NAME', charset='utf8mb4', cursorclass=pymysql.cursors.DictCursor)
cur = c.cursor()
cur.execute('''$query''')
rows = cur.fetchall()
if rows:
    keys = rows[0].keys()
    print('  ' + ' | '.join(keys))
    print('  ' + '-'*80)
    for r in rows:
        print('  ' + ' | '.join([str(v)[:40] for v in r.values()]))
    print(f'\n  共 {len(rows)} 行')
else:
    print('  (无结果)')
c.close()
"
fi
