# 🚀 ЧЕК-ЛИСТ БЕЗОПАСНОГО ЗАПУСКА MEV БОТА

## ⚠️ КРИТИЧНО: РИСКИ CLOSED-SOURCE БИНАРНИКА

**Этот бот использует закрытый исходный код!**

### Меры безопасности:
- [ ] Создан **отдельный** кошелек только для бота
- [ ] Никогда не держать на кошельке больше **5-10 SOL**
- [ ] Ежедневно выводить прибыль на холодный кошелек
- [ ] Настроен мониторинг сетевого трафика

```bash
# Мониторинг исходящих соединений
sudo apt install nethogs -y
sudo nethogs

# Или детальный анализ (в отдельном терминале)
sudo tcpdump -i any -n 'tcp and not port 22' -w bot-traffic.pcap
```

---

## 📋 ШАГ 1: ПОЛУЧИТЬ НЕДОСТАЮЩИЕ СЕРВИСЫ

### ✅ Есть у вас:
- [x] Сервер: 8 CPU, 12GB RAM, Ubuntu 22.04, NL
- [x] Helius RPC доступ
- [x] Кошелек с 1 SOL
- [x] Базовые навыки Linux + Docker

### ❌ Нужно получить СРОЧНО:

#### A) **Yellowstone gRPC от Helius**
```bash
# 1. Перейти на https://dashboard.helius.dev/
# 2. Найти раздел "gRPC" или "Yellowstone"
# 3. Скопировать:
#    - gRPC endpoint: grpc.helius-rpc.com:443
#    - Token (если требуется)
```

**Альтернативы если у Helius нет:**
- Triton (от Mango): https://triton.one/
- Shyft: https://shyft.to/
- Свой узел (сложно)

#### B) **Jito UUID** (КРИТИЧНО!)
Без этого MEV не работает!

**Способ 1: Официальная регистрация**
```bash
# 1. Перейти на https://www.jito.wtf/
# 2. Найти форму регистрации
# 3. Указать:
#    - Use case: MEV Arbitrage Bot
#    - Expected QPS: 10-50
# 4. Дождаться одобрения (1-7 дней)
```

**Способ 2: Discord Jito Foundation**
```bash
# 1. Discord: https://discord.gg/jito
# 2. Канал: #api-access
# 3. Заполнить форму / запросить доступ
```

---

## 📋 ШАГ 2: СОЗДАТЬ ОТДЕЛЬНЫЙ КОШЕЛЕК

```bash
# НА ВАШЕМ ЛОКАЛЬНОМ КОМПЬЮТЕРЕ (НЕ НА СЕРВЕРЕ!)
solana-keygen new --outfile ~/mev-bot-wallet.json

# Записать seed phrase в безопасное место!
# Скопировать ТОЛЬКО публичный адрес

# Посмотреть адрес
solana-keygen pubkey ~/mev-bot-wallet.json

# Экспортировать приватный ключ (base58)
solana-keygen pubkey ~/mev-bot-wallet.json --output json
# Скопируйте массив чисел - это ваш private_key
```

**Пополнить кошелек:**
```bash
# Отправить 0.5 SOL для начала (для gas fees)
# С вашего основного кошелька через Phantom/Solflare
```

---

## 📋 ШАГ 3: НАСТРОИТЬ КОНФИГУРАЦИЮ

```bash
# На вашем сервере
cd /home/user/rust-mev-bot-shared

# Использовать минимальный конфиг
cp config-minimal-start.yaml config.yaml

# Отредактировать критичные параметры
nano config.yaml
```

**Что изменить в config.yaml:**

```yaml
# 1. Приватный ключ (ОТДЕЛЬНЫЙ КОШЕЛЕК!)
private_key: "[ВАШ_МАССИВ_ЧИСЕЛ_СЮДА]"

# 2. Helius RPC URL
rpc_url: "https://mainnet.helius-rpc.com?api-key=ВАШ_API_KEY"

# 3. Yellowstone gRPC (после получения!)
yellowstone_grpc_url: "grpc.helius-rpc.com:443"
yellowstone_grpc_token: "ВАШ_ТОКЕН"  # если требуется

# 4. Jito UUID (после получения!)
jito_uuid_config:
  - uuid: "ВАШ_JITO_UUID"
    rate_limit: 10
```

---

## 📋 ШАГ 4: УСТАНОВИТЬ ЗАВИСИМОСТИ

```bash
# Обновить систему
sudo apt update && sudo apt upgrade -y

# Установить yq (для YAML парсинга)
sudo wget -qO /usr/local/bin/yq https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64
sudo chmod +x /usr/local/bin/yq

# Установить jq (для JSON парсинга)
sudo apt install jq -y

# Проверить
yq --version
jq --version

# Установить мониторинг (опционально)
sudo apt install nethogs htop iotop -y
```

---

## 📋 ШАГ 5: ПОДГОТОВКА К ЗАПУСКУ

```bash
cd /home/user/rust-mev-bot-shared

# Дать права на выполнение
chmod +x run.sh run-jup.sh rust-mev-bot metis-binary

# Проверить конфиг
yq '.' config.yaml | head -20

# Убедиться что файлы на месте
ls -lh rust-mev-bot metis-binary
```

---

## 📋 ШАГ 6: ПЕРВЫЙ ТЕСТОВЫЙ ЗАПУСК

### ВАЖНО: Запускайте в screen/tmux!

```bash
# Установить screen
sudo apt install screen -y

# Создать сессию
screen -S mev-bot

# Запустить бота
./run.sh

# Отсоединиться: Ctrl+A, затем D
# Вернуться: screen -r mev-bot
```

### Ожидаемое поведение:

```
[INFO] Установка зависимостей...
[INFO] Загрузка списка токенов...
[INFO] Запуск Jupiter API на порту 18080...
[INFO] Jupiter сервис запущен (PID: XXXXX)
[INFO] Запуск MEV бота...
[INFO] Бот подключился к Yellowstone gRPC
[INFO] Найдено X токенов для торговли
[INFO] Начат поиск арбитражных возможностей...
```

### Проверить логи:

```bash
# Jupiter логи
tail -f jupiter-api.log

# Процессы
ps aux | grep rust-mev-bot
ps aux | grep metis-binary

# Системная нагрузка
htop

# Сетевая активность
sudo nethogs
```

---

## 📋 ШАГ 7: МОНИТОРИНГ ПЕРВЫХ 24 ЧАСОВ

### Что проверять каждые 2-4 часа:

**1. Баланс кошелька:**
```bash
# Проверить через Solscan
https://solscan.io/account/ВАШ_АДРЕС

# Или через CLI
solana balance ВАШ_АДРЕС
```

**2. Логи транзакций:**
```bash
# Фильтровать успешные сделки
grep "successful" jupiter-api.log | tail -20

# Фильтровать ошибки
grep -i "error\|failed" jupiter-api.log | tail -20
```

**3. Производительность сервера:**
```bash
# CPU и RAM
htop

# Сетевой трафик
sudo iotop -o
```

**4. Метрики Prometheus:**
```bash
# Открыть в браузере
http://ВАШ_IP:9090/metrics

# Ключевые метрики:
# - total_opportunities (найдено возможностей)
# - successful_trades (успешных сделок)
# - total_profit (общая прибыль)
```

---

## 📋 ШАГ 8: ПОСЛЕ 24 ЧАСОВ ТЕСТИРОВАНИЯ

### Если все работает хорошо:

**A) Увеличить параметры постепенно:**

```yaml
# В config.yaml

# 1. Больше токенов
max_tokens_limit: 30  # было 20

# 2. Больше потоков (у вас 8 CPU)
thread_count: 6       # было 4
max_concurrent: 2     # было 1

# 3. Больше объемы торговли
trade_range:
  - 10    # ~0.01 USDC
  - 50    # ~0.05 USDC
  - 100   # ~0.1 USDC
  - 500   # ~0.5 USDC  ← новое
  - 1000  # ~1 USDC    ← новое
```

**B) Перезапустить:**
```bash
# Остановить
./kill-process.sh

# Запустить снова
./run.sh
```

---

## 📋 ШАГ 9: МАСШТАБИРОВАНИЕ (ЧЕРЕЗ 1-2 НЕДЕЛИ)

### Когда бот стабилен и прибылен:

**A) Включить мультихоп:**
```yaml
only_direct_routes: false
restrict_intermediate_tokens: true
```

**B) Включить spam стратегию:**
```yaml
spam_config:
  enabled: true
  helius_config:
    enable: true
    url: "http://ams-sender.helius-rpc.com/fast"
    trigger_mint_profit_sol: 0.1
```

**C) Добавить больше IP адресов:**
```yaml
proxy_config:
  enable_proxy: true
  proxy_type: "socks5"
  proxy_addrs:
    - "IP1:PORT"
    - "IP2:PORT"
    # ... до 16+
```

---

## 🛑 КОГДА ОСТАНОВИТЬ БОТ НЕМЕДЛЕННО

- ❌ Баланс кошелька уменьшается (больше трат чем прибыли)
- ❌ Постоянные ошибки "rate limit exceeded"
- ❌ CPU загрузка 100% постоянно
- ❌ Подозрительный сетевой трафик (неизвестные IP)
- ❌ Транзакции идут на неизвестные адреса

```bash
# СРОЧНАЯ ОСТАНОВКА
./kill-process.sh

# Проверить последние транзакции
# https://solscan.io/account/ВАШ_АДРЕС
```

---

## 📊 ОЖИДАЕМЫЕ РЕЗУЛЬТАТЫ (РЕАЛИСТИЧНО)

**Первые 24 часа (тестовый режим):**
- Прибыль: 0 - 0.01 SOL
- Цель: Убедиться что все работает без ошибок

**Первая неделя (минимальные параметры):**
- Прибыль: 0.05 - 0.2 SOL/день
- Расходы gas: ~0.02 SOL/день

**После оптимизации (1-2 месяца):**
- Прибыль: 0.5 - 2 SOL/день (при хороших условиях)
- Зависит от: рынка, конкуренции, вашей инфраструктуры

**Не ожидайте:**
- ❌ Мгновенной прибыли
- ❌ Гарантированного дохода
- ❌ Стабильной прибыли каждый день

---

## 🆘 ПОМОЩЬ И ПОДДЕРЖКА

**Официальные ресурсы:**
- Документация: https://rust-mev-bot.solboxs.com/
- Discord: https://discord.gg/rCBZy4ZKZD

**Полезные ссылки:**
- Solscan: https://solscan.io/
- Jupiter: https://jup.ag/
- Jito: https://www.jito.wtf/
- Helius Dashboard: https://dashboard.helius.dev/

---

## ✅ ФИНАЛЬНЫЙ ЧЕК-ЛИСТ ПЕРЕД ЗАПУСКОМ

- [ ] Yellowstone gRPC получен и настроен
- [ ] Jito UUID получен и настроен
- [ ] Отдельный кошелек создан
- [ ] Кошелек пополнен (минимум 0.5 SOL)
- [ ] config.yaml настроен с минимальными параметрами
- [ ] Зависимости установлены (yq, jq)
- [ ] Права на выполнение установлены (chmod +x)
- [ ] Мониторинг сетевого трафика настроен
- [ ] Запущен в screen/tmux сессии
- [ ] Первый запуск успешен (нет критичных ошибок)

---

## 🎯 СЛЕДУЮЩИЕ ШАГИ

После успешного запуска и тестирования, вернитесь к основному плану:
- Смотрите раздел **ФАЗА 4: ОПТИМИЗАЦИЯ И МАСШТАБИРОВАНИЕ**
- Постепенно включайте продвинутые стратегии
- Добавляйте больше IP адресов
- Масштабируйте параметры производительности

**Удачи! 🚀**
