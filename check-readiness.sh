#!/bin/bash

# Скрипт проверки готовности к запуску MEV бота
# Проверяет все зависимости, конфигурацию и сервисы

# Цвета для вывода
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=================================="
echo "🔍 ПРОВЕРКА ГОТОВНОСТИ MEV БОТА"
echo "=================================="
echo ""

# Счетчики
CRITICAL_ERRORS=0
WARNINGS=0
READY=0

# Функции для вывода
check_ok() {
    echo -e "${GREEN}✅ $1${NC}"
    READY=$((READY + 1))
}

check_warn() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    WARNINGS=$((WARNINGS + 1))
}

check_error() {
    echo -e "${RED}❌ $1${NC}"
    CRITICAL_ERRORS=$((CRITICAL_ERRORS + 1))
}

# 1. Проверка системных требований
echo "📊 СИСТЕМНЫЕ ТРЕБОВАНИЯ:"
echo "---"

# CPU
CPU_CORES=$(nproc)
if [ "$CPU_CORES" -ge 8 ]; then
    check_ok "CPU: $CPU_CORES ядер (рекомендуется 8+)"
elif [ "$CPU_CORES" -ge 4 ]; then
    check_warn "CPU: $CPU_CORES ядер (минимум 4, рекомендуется 8+)"
else
    check_error "CPU: $CPU_CORES ядер (недостаточно! Минимум 4)"
fi

# RAM
TOTAL_RAM=$(free -g | awk '/^Mem:/{print $2}')
if [ "$TOTAL_RAM" -ge 8 ]; then
    check_ok "RAM: ${TOTAL_RAM}GB (рекомендуется 8GB+)"
elif [ "$TOTAL_RAM" -ge 4 ]; then
    check_warn "RAM: ${TOTAL_RAM}GB (минимум 4GB, рекомендуется 8GB+)"
else
    check_error "RAM: ${TOTAL_RAM}GB (недостаточно! Минимум 4GB)"
fi

# Disk space
DISK_SPACE=$(df -h . | awk 'NR==2 {print $4}')
check_ok "Свободное место: $DISK_SPACE"

echo ""

# 2. Проверка зависимостей
echo "🔧 ЗАВИСИМОСТИ:"
echo "---"

# yq
if command -v yq &> /dev/null; then
    YQ_VERSION=$(yq --version 2>&1 | head -n1)
    check_ok "yq установлен: $YQ_VERSION"
else
    check_error "yq не установлен! Установите: sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 && sudo chmod +x /usr/local/bin/yq"
fi

# jq
if command -v jq &> /dev/null; then
    JQ_VERSION=$(jq --version 2>&1)
    check_ok "jq установлен: $JQ_VERSION"
else
    check_error "jq не установлен! Установите: sudo apt install jq -y"
fi

# curl
if command -v curl &> /dev/null; then
    check_ok "curl установлен"
else
    check_error "curl не установлен! Установите: sudo apt install curl -y"
fi

echo ""

# 3. Проверка файлов проекта
echo "📁 ФАЙЛЫ ПРОЕКТА:"
echo "---"

# Бинарники
if [ -f "rust-mev-bot" ]; then
    if [ -x "rust-mev-bot" ]; then
        check_ok "rust-mev-bot найден и исполняемый"
    else
        check_warn "rust-mev-bot найден, но не исполняемый. Выполните: chmod +x rust-mev-bot"
    fi
else
    check_error "rust-mev-bot не найден!"
fi

if [ -f "metis-binary" ]; then
    if [ -x "metis-binary" ]; then
        check_ok "metis-binary (Jupiter) найден и исполняемый"
    else
        check_warn "metis-binary найден, но не исполняемый. Выполните: chmod +x metis-binary"
    fi
else
    check_error "metis-binary не найден!"
fi

# Скрипты
for script in "run.sh" "run-jup.sh" "kill-process.sh"; do
    if [ -f "$script" ]; then
        if [ -x "$script" ]; then
            check_ok "$script найден и исполняемый"
        else
            check_warn "$script найден, но не исполняемый. Выполните: chmod +x $script"
        fi
    else
        check_error "$script не найден!"
    fi
done

echo ""

# 4. Проверка конфигурации
echo "⚙️  КОНФИГУРАЦИЯ:"
echo "---"

if [ ! -f "config.yaml" ]; then
    check_error "config.yaml не найден! Скопируйте config-minimal-start.yaml: cp config-minimal-start.yaml config.yaml"
else
    check_ok "config.yaml найден"

    # Проверка критичных параметров
    PRIVATE_KEY=$(yq -r '.private_key // "not_set"' config.yaml 2>/dev/null)
    if [[ "$PRIVATE_KEY" == "not_set" ]] || [[ "$PRIVATE_KEY" == "" ]] || [[ "$PRIVATE_KEY" == *"ВАШ"* ]]; then
        check_error "private_key не настроен в config.yaml!"
    else
        check_ok "private_key настроен (длина: ${#PRIVATE_KEY} символов)"
    fi

    RPC_URL=$(yq -r '.rpc_url // "not_set"' config.yaml 2>/dev/null)
    if [[ "$RPC_URL" == "not_set" ]] || [[ "$RPC_URL" == "http://xxxx" ]] || [[ "$RPC_URL" == *"ВАШ"* ]]; then
        check_error "rpc_url не настроен в config.yaml!"
    else
        check_ok "rpc_url настроен: $RPC_URL"
    fi

    GRPC_URL=$(yq -r '.yellowstone_grpc_url // "not_set"' config.yaml 2>/dev/null)
    if [[ "$GRPC_URL" == "not_set" ]] || [[ "$GRPC_URL" == "http://xxxx" ]] || [[ "$GRPC_URL" == *"ВАШ"* ]]; then
        check_error "yellowstone_grpc_url не настроен в config.yaml! (КРИТИЧНО)"
    else
        check_ok "yellowstone_grpc_url настроен: $GRPC_URL"
    fi

    JITO_UUID=$(yq -r '.jito_uuid_config[0].uuid // "not_set"' config.yaml 2>/dev/null)
    if [[ "$JITO_UUID" == "not_set" ]] || [[ "$JITO_UUID" == "xxxx" ]] || [[ "$JITO_UUID" == *"ВАШ"* ]]; then
        check_error "jito_uuid не настроен в config.yaml! (КРИТИЧНО)"
    else
        check_ok "jito_uuid настроен: $JITO_UUID"
    fi

    THREAD_COUNT=$(yq -r '.thread_count // 0' config.yaml 2>/dev/null)
    if [ "$THREAD_COUNT" -gt 0 ]; then
        if [ "$THREAD_COUNT" -le "$CPU_CORES" ]; then
            check_ok "thread_count: $THREAD_COUNT (подходит для $CPU_CORES CPU)"
        else
            check_warn "thread_count: $THREAD_COUNT (больше чем CPU ядер: $CPU_CORES)"
        fi
    fi
fi

echo ""

# 5. Проверка сетевого доступа
echo "🌐 СЕТЕВОЙ ДОСТУП:"
echo "---"

# Проверка доступа к Solana RPC
if [ -f "config.yaml" ]; then
    RPC_URL=$(yq -r '.rpc_url // ""' config.yaml 2>/dev/null)
    if [[ "$RPC_URL" != "" ]] && [[ "$RPC_URL" != "http://xxxx" ]] && [[ "$RPC_URL" != *"ВАШ"* ]]; then
        if curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$RPC_URL" | grep -q "200\|405\|403"; then
            check_ok "RPC доступен: $RPC_URL"
        else
            check_error "RPC недоступен: $RPC_URL"
        fi
    else
        check_warn "RPC URL не настроен, проверка пропущена"
    fi
fi

# Проверка интернет соединения
if ping -c 1 google.com &> /dev/null; then
    check_ok "Интернет соединение работает"
else
    check_error "Нет интернет соединения!"
fi

echo ""

# 6. Проверка мониторинга
echo "📈 МОНИТОРИНГ (ОПЦИОНАЛЬНО):"
echo "---"

if command -v nethogs &> /dev/null; then
    check_ok "nethogs установлен (мониторинг сети)"
else
    check_warn "nethogs не установлен (рекомендуется для мониторинга). Установите: sudo apt install nethogs -y"
fi

if command -v htop &> /dev/null; then
    check_ok "htop установлен (мониторинг системы)"
else
    check_warn "htop не установлен (рекомендуется). Установите: sudo apt install htop -y"
fi

if command -v screen &> /dev/null; then
    check_ok "screen установлен (фоновый запуск)"
else
    check_warn "screen не установлен (рекомендуется). Установите: sudo apt install screen -y"
fi

echo ""
echo "=================================="
echo "📊 ИТОГОВЫЙ ОТЧЕТ:"
echo "=================================="
echo ""

TOTAL_CHECKS=$((READY + WARNINGS + CRITICAL_ERRORS))
echo "Всего проверок: $TOTAL_CHECKS"
echo -e "${GREEN}✅ Готово: $READY${NC}"
echo -e "${YELLOW}⚠️  Предупреждений: $WARNINGS${NC}"
echo -e "${RED}❌ Критичных ошибок: $CRITICAL_ERRORS${NC}"
echo ""

# Вердикт
if [ "$CRITICAL_ERRORS" -eq 0 ]; then
    if [ "$WARNINGS" -eq 0 ]; then
        echo -e "${GREEN}🎉 ВСЕ ГОТОВО К ЗАПУСКУ!${NC}"
        echo ""
        echo "Запустите бота командой:"
        echo "  ./run.sh"
    else
        echo -e "${YELLOW}⚠️  ГОТОВО К ЗАПУСКУ С ПРЕДУПРЕЖДЕНИЯМИ${NC}"
        echo ""
        echo "Рекомендуется исправить предупреждения, но можно запускать."
        echo "Запустите бота командой:"
        echo "  ./run.sh"
    fi
else
    echo -e "${RED}❌ НЕ ГОТОВО К ЗАПУСКУ!${NC}"
    echo ""
    echo "Исправьте критичные ошибки выше перед запуском."
    echo ""
    echo "Основные недостающие компоненты:"
    if [[ ! -f "config.yaml" ]]; then
        echo "  - Создайте config.yaml из примера"
    fi
    if yq -r '.private_key // "not_set"' config.yaml 2>/dev/null | grep -q "not_set\|ВАШ"; then
        echo "  - Настройте private_key в config.yaml"
    fi
    if yq -r '.yellowstone_grpc_url // "not_set"' config.yaml 2>/dev/null | grep -q "not_set\|xxxx\|ВАШ"; then
        echo "  - Получите и настройте Yellowstone gRPC (см. SERVICES_SETUP_GUIDE.md)"
    fi
    if yq -r '.jito_uuid_config[0].uuid // "not_set"' config.yaml 2>/dev/null | grep -q "not_set\|xxxx\|ВАШ"; then
        echo "  - Получите и настройте Jito UUID (см. SERVICES_SETUP_GUIDE.md)"
    fi
    echo ""
    echo "Подробная инструкция: STARTUP_CHECKLIST.md"
fi

echo ""
exit $CRITICAL_ERRORS
