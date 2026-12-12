#!/bin/bash
# Лабораторная работа №2
# Скрипт мониторинга системы и проверки установленных утилит

echo "=============================================="
echo "     ОТЧЁТ О СОСТОЯНИИ СИСТЕМЫ"
echo "=============================================="
echo ""

# ---------- 1. Дата и время ----------
echo "--- Текущая дата и время ---"
date '+%Y-%m-%d %H:%M:%S (%A)'
echo ""

# ---------- 2. Загрузка процессора ----------
echo "--- Загрузка процессора ---"
echo -n "Load average (1/5/15 мин): "
cat /proc/loadavg | awk '{print $1, $2, $3}'

CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d. -f1)
if [ -n "$CPU_IDLE" ]; then
    echo "CPU usage: $((100 - CPU_IDLE))%  (idle: ${CPU_IDLE}%)"
else
    echo "CPU usage: (не удалось получить через top)"
fi

echo "Ядер CPU: $(nproc)"
echo ""

# ---------- 3. Диски и их загрузка ----------
echo "--- Диски и их загрузка ---"
echo "Количество физических дисков (без loop/rom):"
lsblk -d -o NAME,SIZE,TYPE 2>/dev/null | grep -v -E 'loop|rom' | tail -n +2 | wc -l
echo ""
echo "Использование файловых систем:"
df -h -x tmpfs -x devtmpfs 2>/dev/null
echo ""

# ---------- 4. Проверка утилит ----------
echo "--- Проверка установленных утилит ---"

check_tool() {
    local name="$1"
    shift
    for cmd in "$@"; do
        if command -v "$cmd" >/dev/null 2>&1; then
            local path
            path=$(command -v "$cmd")
            printf "  [УСТАНОВЛЕНА]  %-8s -> %s\n" "$name" "$path"
            return 0
        fi
    done
    printf "  [НЕ УСТАНОВЛЕНА] %-8s\n" "$name"
    return 1
}

check_tool "git"    git
check_tool "curl"   curl
check_tool "wget"   wget
check_tool "apache" apache2 httpd apachectl
check_tool "docker" docker
check_tool "htop"   htop

echo ""
echo "=============================================="
echo "     ОТЧЁТ ЗАВЕРШЁН"
echo "=============================================="
