# 🌐 Руководство по развертыванию собственного Yellowstone gRPC

> **⚠️ ВНИМАНИЕ:** Поднятие собственного Yellowstone gRPC узла - это **сложная и дорогостоящая** задача, требующая мощного оборудования и технических знаний. Для большинства пользователей **рекомендуется использовать платные сервисы** (Helius, Triton).

---

## 📊 ОЦЕНКА ЦЕЛЕСООБРАЗНОСТИ

### Когда имеет смысл свой узел:

✅ **ДА, если:**
- Планируете запускать **5+ MEV ботов** одновременно
- Нужна **минимальная латентность** (colocation с Jito узлами)
- Бюджет >$500/месяц на инфраструктуру
- Есть опыт администрирования Linux серверов
- Долгосрочная перспектива (6+ месяцев)

❌ **НЕТ, если:**
- Только начинаете (используйте Helius/Triton)
- Бюджет <$300/месяц
- Нет опыта с системным администрированием
- Нужен быстрый старт

### Сравнение стоимости:

| Вариант | Стоимость/месяц | Сложность | Латентность |
|---------|-----------------|-----------|-------------|
| **Helius Pro** | $150-300 | Низкая | Средняя |
| **Triton** | $300-500 | Низкая | Низкая |
| **Свой узел** | $400-1000+ | Высокая | Очень низкая* |

*при правильной настройке и colocation

---

## 🖥️ СИСТЕМНЫЕ ТРЕБОВАНИЯ

### Вариант 1: RPC узел + Yellowstone (РЕКОМЕНДУЕТСЯ для MEV)

**Минимальные требования:**
- CPU: 16 ядер / 32 потока (AMD Ryzen 9 / Threadripper / Intel Xeon)
- RAM: 256GB DDR4 (128GB минимум, но не рекомендуется)
- Диск: 2TB NVMe SSD (лучше 4TB)
- Сеть: 1 Gbit/s симметричный (10 Gbit/s идеально)

**Рекомендуемая конфигурация:**
- CPU: AMD Ryzen 9 5950X / Threadripper 3970X
- RAM: 256GB DDR4 3200MHz
- Диск: 4TB NVMe Gen4 (Samsung 990 Pro)
- Сеть: 10 Gbit/s симметричный

**Ориентировочная стоимость:**
- Bare metal сервер: $400-800/месяц
- Colocation: $300-600/месяц + стоимость оборудования

### Вариант 2: Полный валидатор (НЕ обязательно для MEV)

**Требования выше:**
- CPU: 32+ ядра
- RAM: 512GB+
- Диск: 4TB+ NVMe
- Сеть: 10 Gbit/s+

**Стоимость:** $1000-2000+/месяц

⚠️ **Для MEV бота достаточно RPC узла!** Полный валидатор не нужен.

---

## 📦 АРХИТЕКТУРА РАЗВЕРТЫВАНИЯ

### Компоненты:

```
┌─────────────────────────────────────┐
│   MEV Bot (ваш текущий сервер)     │
│   8 CPU, 12GB RAM                   │
│          ↓ gRPC                     │
└─────────────────────────────────────┘
             ↓
┌─────────────────────────────────────┐
│  Yellowstone gRPC Server            │
│  (отдельный мощный сервер)          │
│  16+ CPU, 256GB RAM, 4TB NVMe       │
│          ↓                           │
│  Solana RPC Node                    │
│  + Yellowstone Plugin               │
└─────────────────────────────────────┘
             ↓
       Solana Network
```

---

## 🚀 ПОШАГОВАЯ УСТАНОВКА

### ЭТАП 1: Подготовка сервера

```bash
# SSH в новый мощный сервер
ssh root@ваш-yellowstone-сервер

# Обновление системы (Ubuntu 22.04 LTS)
apt update && apt upgrade -y

# Установка зависимостей
apt install -y \
    build-essential \
    pkg-config \
    libssl-dev \
    libudev-dev \
    git \
    curl \
    wget \
    htop \
    iotop \
    nvme-cli \
    sysstat

# Создание пользователя solana
useradd -m -s /bin/bash solana
usermod -aG sudo solana
```

### ЭТАП 2: Оптимизация системы

```bash
# Увеличить лимиты файловых дескрипторов
cat >> /etc/security/limits.conf <<EOF
solana soft nofile 1000000
solana hard nofile 1000000
* soft nofile 1000000
* hard nofile 1000000
EOF

# Настройка sysctl
cat >> /etc/sysctl.conf <<EOF
# Solana оптимизация
net.core.rmem_default = 134217728
net.core.rmem_max = 134217728
net.core.wmem_default = 134217728
net.core.wmem_max = 134217728
vm.max_map_count = 1000000
kernel.nmi_watchdog = 0
EOF

# Применить изменения
sysctl -p

# Отключить swap (критично для производительности!)
swapoff -a
sed -i '/swap/d' /etc/fstab
```

### ЭТАП 3: Установка Rust

```bash
# Переключиться на пользователя solana
su - solana

# Установить Rust
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
source ~/.cargo/env

# Проверить версию
rustc --version
cargo --version
```

### ЭТАП 4: Установка Solana CLI

```bash
# Установить последнюю stable версию
sh -c "$(curl -sSfL https://release.solana.com/stable/install)"

# Добавить в PATH
echo 'export PATH="$HOME/.local/share/solana/install/active_release/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc

# Проверить версию
solana --version
# Ожидается: solana-cli 1.18.x (или новее)
```

### ЭТАП 5: Установка Yellowstone gRPC плагина

```bash
# Клонировать репозиторий
cd ~
git clone https://github.com/rpcpool/yellowstone-grpc.git
cd yellowstone-grpc

# Проверить последний релиз
git fetch --tags
git checkout $(git describe --tags `git rev-list --tags --max-count=1`)

# Собрать плагин (займет 10-30 минут!)
cargo build --release --bin yellowstone-grpc-geyser

# Проверить что собралось
ls -lh target/release/libyellowstone_grpc_geyser.so

# Скопировать в системную директорию
sudo mkdir -p /opt/solana/plugins
sudo cp target/release/libyellowstone_grpc_geyser.so /opt/solana/plugins/
```

### ЭТАП 6: Создание директорий для данных

```bash
# Создать директорию для ledger (на NVMe диске!)
# Предположим что NVMe примонтирован как /mnt/solana
sudo mkdir -p /mnt/solana/ledger
sudo mkdir -p /mnt/solana/accounts
sudo mkdir -p /mnt/solana/snapshots

# Установить права
sudo chown -R solana:solana /mnt/solana
```

### ЭТАП 7: Конфигурация Yellowstone

```bash
# Создать конфигурационный файл
mkdir -p ~/config
nano ~/config/yellowstone-grpc-config.json
```

**Содержимое `yellowstone-grpc-config.json`:**

```json
{
  "libpath": "/opt/solana/plugins/libyellowstone_grpc_geyser.so",
  "log": {
    "level": "info"
  },
  "grpc": {
    "address": "0.0.0.0:10000",
    "max_decoding_message_size": "134217728",
    "channel_capacity": "100000",
    "unary_concurrency_limit": 100,
    "unary_disabled": false
  },
  "prometheus": {
    "address": "0.0.0.0:9090"
  },
  "block_fail_action": "log"
}
```

### ЭТАП 8: Конфигурация Solana RPC

```bash
# Создать systemd service
sudo nano /etc/systemd/system/solana-rpc.service
```

**Содержимое `solana-rpc.service`:**

```ini
[Unit]
Description=Solana RPC Node with Yellowstone gRPC
After=network.target
Wants=network-online.target

[Service]
Type=simple
User=solana
Group=solana
LimitNOFILE=1000000
WorkingDirectory=/home/solana
Environment="PATH=/home/solana/.local/share/solana/install/active_release/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
Environment="RUST_LOG=info"

ExecStart=/home/solana/.local/share/solana/install/active_release/bin/solana-validator \
    --identity /home/solana/validator-keypair.json \
    --ledger /mnt/solana/ledger \
    --accounts /mnt/solana/accounts \
    --snapshots /mnt/solana/snapshots \
    --entrypoint entrypoint.mainnet-beta.solana.com:8001 \
    --entrypoint entrypoint2.mainnet-beta.solana.com:8001 \
    --entrypoint entrypoint3.mainnet-beta.solana.com:8001 \
    --entrypoint entrypoint4.mainnet-beta.solana.com:8001 \
    --entrypoint entrypoint5.mainnet-beta.solana.com:8001 \
    --known-validator 7Np41oeYqPefeNQEHSv1UDhYrehxin3NStELsSKCT4K2 \
    --known-validator GdnSyH3YtwcxFvQrVVJMm1JhTS4QVX7MFsX56uJLUfiZ \
    --known-validator DE1bawNcRJB9rVm3buyMVfr8mBEoyyu73NBovf2oXJsJ \
    --known-validator CakcnaRDHka2gXyfbEd2d3xsvkJkqsLw2akB3zsN1D2S \
    --expected-genesis-hash 5eykt4UsFv8P8NJdTREpY1vzqKqZKvdpKuc147dw2N9d \
    --only-known-rpc \
    --no-voting \
    --full-rpc-api \
    --rpc-port 8899 \
    --rpc-bind-address 0.0.0.0 \
    --private-rpc \
    --dynamic-port-range 8000-8020 \
    --wal-recovery-mode skip_any_corrupted_record \
    --limit-ledger-size 100000000 \
    --enable-rpc-transaction-history \
    --enable-cpi-and-log-storage \
    --account-index program-id \
    --account-index spl-token-owner \
    --account-index spl-token-mint \
    --geyser-plugin-config /home/solana/config/yellowstone-grpc-config.json \
    --log -

Restart=on-failure
RestartSec=30

[Install]
WantedBy=multi-user.target
```

### ЭТАП 9: Создание validator keypair

```bash
# Сгенерировать keypair для идентификации узла
solana-keygen new --outfile ~/validator-keypair.json --no-bip39-passphrase

# Установить права
chmod 600 ~/validator-keypair.json
```

### ЭТАП 10: Первый запуск

```bash
# Активировать сервис
sudo systemctl daemon-reload
sudo systemctl enable solana-rpc

# Запустить
sudo systemctl start solana-rpc

# Проверить статус
sudo systemctl status solana-rpc

# Следить за логами
sudo journalctl -u solana-rpc -f
```

**⏰ ОЖИДАНИЕ:** Первая синхронизация займет **24-72 часа**!

---

## 📊 МОНИТОРИНГ И ПРОВЕРКА

### Проверка RPC узла:

```bash
# Проверить что RPC отвечает
curl http://localhost:8899 -X POST -H "Content-Type: application/json" -d '
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "getHealth"
}'

# Ожидается: {"jsonrpc":"2.0","result":"ok","id":1}

# Проверить слот (должен расти)
solana slot -u http://localhost:8899
```

### Проверка Yellowstone gRPC:

```bash
# Установить grpcurl
go install github.com/fullstorydev/grpcurl/cmd/grpcurl@latest

# Проверить gRPC endpoint
~/go/bin/grpcurl -plaintext localhost:10000 list

# Ожидается список сервисов:
# geyser.Geyser
# grpc.health.v1.Health
```

### Мониторинг метрик (Prometheus):

```bash
# Метрики Yellowstone доступны на порту 9090
curl http://localhost:9090/metrics

# Ключевые метрики:
# - yellowstone_grpc_subscriptions_total
# - yellowstone_grpc_messages_sent_total
# - yellowstone_grpc_slot_updates_total
```

### Мониторинг ресурсов:

```bash
# CPU, RAM, Disk
htop

# Disk I/O
sudo iotop -o

# Сетевая активность
sudo nethogs

# Статистика Solana узла
solana catchup --our-localhost
```

---

## 🔒 БЕЗОПАСНОСТЬ

### Настройка файрвола (UFW):

```bash
# Установить UFW
sudo apt install ufw -y

# Разрешить SSH
sudo ufw allow 22/tcp

# Разрешить gRPC (только с вашего MEV бота!)
sudo ufw allow from ВАШ_MEV_BOT_IP to any port 10000 proto tcp

# Разрешить Prometheus (только локально)
sudo ufw allow from 127.0.0.1 to any port 9090 proto tcp

# Разрешить Solana P2P
sudo ufw allow 8000:8020/tcp
sudo ufw allow 8000:8020/udp

# Закрыть RPC от внешнего мира
# (доступен только локально)

# Включить
sudo ufw enable
```

### Аутентификация gRPC (опционально):

Для production рекомендуется настроить:
- TLS сертификаты
- Token-based аутентификацию
- Rate limiting

См. документацию: https://github.com/rpcpool/yellowstone-grpc#authentication

---

## 🔧 НАСТРОЙКА MEV БОТА ДЛЯ ИСПОЛЬЗОВАНИЯ ВАШЕГО gRPC

```bash
# На вашем MEV боте (8 CPU, 12GB RAM)
nano ~/rust-mev-bot-shared/config.yaml
```

**Изменить:**

```yaml
# Использовать свой Yellowstone gRPC
yellowstone_grpc_url: "http://ВАШ_YELLOWSTONE_IP:10000"
yellowstone_grpc_token: ""  # Если не настроили аутентификацию

# Можно также использовать свой RPC
rpc_url: "http://ВАШ_YELLOWSTONE_IP:8899"
```

**Тестирование подключения:**

```bash
# Проверить доступность gRPC
telnet ВАШ_YELLOWSTONE_IP 10000

# Если доступен - готово!
```

---

## 💰 ОЦЕНКА ЗАТРАТ

### Вариант 1: Аренда bare metal сервера

**Провайдеры:**
- **Hetzner Dedicated (Германия/Финляндия)**
  - AMD Ryzen 9 5950X, 128GB RAM, 2x2TB NVMe
  - ~€130-180/месяц (~$140-200)
  - + upgrade RAM до 256GB: +€100/месяц

- **OVH (Франция/Канада)**
  - AMD EPYC, 256GB RAM, 4TB NVMe
  - ~$200-400/месяц

- **Vultr Bare Metal**
  - Intel Xeon, 256GB RAM, 4TB NVMe
  - ~$400-600/месяц

### Вариант 2: Colocation (собственное оборудование)

**Оборудование (единоразово):**
- AMD Ryzen 9 5950X: $500
- Материнская плата: $300
- 256GB RAM (4x64GB): $800
- 4TB NVMe SSD: $400
- Корпус, БП, охлаждение: $500
- **ИТОГО:** ~$2,500

**Colocation:**
- Датацентр в EU: €100-300/месяц
- Электричество: включено
- Сеть: 1-10 Gbit/s включено

**ROI:** 6-12 месяцев

### Вариант 3: Облачные VPS (НЕ рекомендуется)

AWS/GCP/Azure слишком дороги для Solana узла:
- AWS c6i.8xlarge (32 vCPU, 64GB): $1,100+/месяц
- Диск: +$400/месяц (4TB gp3)
- **ИТОГО:** $1,500+/месяц ❌

---

## 🚨 ТИПИЧНЫЕ ПРОБЛЕМЫ

### 1. Узел не синхронизируется

```bash
# Проверить подключение к сети
solana gossip -u http://localhost:8899

# Если мало пиров - добавить больше entrypoints
# См. https://docs.solana.com/cluster/rpc-endpoints
```

### 2. Недостаточно RAM

```bash
# Проверить использование памяти
free -h

# Solana RPC требует минимум 128GB, лучше 256GB
# Если памяти мало - отключить некоторые индексы:
# Убрать из запуска:
# --enable-cpi-and-log-storage
# --enable-rpc-transaction-history
```

### 3. Диск заполняется

```bash
# Проверить использование
df -h /mnt/solana

# Увеличить лимит ledger (в service файле):
# --limit-ledger-size 50000000  # уменьшить с 100M до 50M

# Или очистить старые snapshot'ы
solana-ledger-tool prune --ledger /mnt/solana/ledger
```

### 4. Yellowstone gRPC не запускается

```bash
# Проверить логи
sudo journalctl -u solana-rpc -f | grep geyser

# Проверить что плагин существует
ls -lh /opt/solana/plugins/libyellowstone_grpc_geyser.so

# Проверить конфиг
cat ~/config/yellowstone-grpc-config.json | jq
```

---

## 📈 ОПТИМИЗАЦИЯ ПРОИЗВОДИТЕЛЬНОСТИ

### 1. Использование ramfs для accounts

```bash
# Создать ramfs (если >256GB RAM)
sudo mkdir -p /mnt/ramdisk
sudo mount -t tmpfs -o size=100G tmpfs /mnt/ramdisk

# Переместить accounts туда
# В systemd service изменить:
# --accounts /mnt/ramdisk/accounts
```

### 2. Разделение диска на несколько NVMe

```bash
# Если есть несколько NVMe дисков:
# --ledger /mnt/nvme1/ledger
# --accounts /mnt/nvme2/accounts
# --snapshots /mnt/nvme3/snapshots
```

### 3. Настройка IRQ affinity

```bash
# Привязать сетевую карту к определенным CPU
# Для минимизации латентности
sudo apt install irqbalance
sudo systemctl disable irqbalance

# Скрипт настройки (пример для enp1s0)
INTERFACE="enp1s0"
for IRQ in $(grep $INTERFACE /proc/interrupts | cut -d: -f1); do
    echo 0000,0000,0000,ffff > /proc/irq/$IRQ/smp_affinity
done
```

---

## 🔄 ОБСЛУЖИВАНИЕ

### Обновление Solana:

```bash
# Переключиться на solana
su - solana

# Обновить до последней версии
solana-install update

# Перезапустить сервис
sudo systemctl restart solana-rpc
```

### Обновление Yellowstone:

```bash
cd ~/yellowstone-grpc
git pull
git checkout $(git describe --tags `git rev-list --tags --max-count=1`)
cargo build --release --bin yellowstone-grpc-geyser
sudo cp target/release/libyellowstone_grpc_geyser.so /opt/solana/plugins/
sudo systemctl restart solana-rpc
```

### Бэкапы:

```bash
# Validator keypair (критично!)
cp ~/validator-keypair.json ~/validator-keypair.json.backup

# Конфиги
tar -czf ~/configs-backup.tar.gz ~/config/

# Скопировать на безопасное место
scp ~/validator-keypair.json.backup user@backup-server:/backups/
```

---

## 🎯 ИТОГОВЫЙ ЧЕКЛИСТ

### Перед запуском:
- [ ] Сервер с минимум 16 CPU, 256GB RAM, 4TB NVMe
- [ ] Ubuntu 22.04 LTS установлена
- [ ] Системные лимиты настроены
- [ ] Rust и Solana CLI установлены
- [ ] Yellowstone плагин собран
- [ ] Конфиги созданы
- [ ] Systemd service настроен
- [ ] Файрвол настроен

### После запуска:
- [ ] Узел синхронизируется (проверить слот)
- [ ] RPC отвечает на запросы
- [ ] Yellowstone gRPC доступен
- [ ] MEV бот подключен и работает
- [ ] Мониторинг настроен
- [ ] Бэкапы автоматизированы

---

## 📚 ДОПОЛНИТЕЛЬНЫЕ РЕСУРСЫ

**Документация:**
- Solana RPC: https://docs.solana.com/running-validator
- Yellowstone gRPC: https://github.com/rpcpool/yellowstone-grpc
- Solana Discord: https://discord.gg/solana

**Полезные инструменты:**
- `solana-watchtower` - мониторинг узла
- `solana-sys-tuner` - автонастройка системы
- Grafana dashboards - визуализация метрик

---

## 💡 АЛЬТЕРНАТИВЫ

### Если свой узел слишком сложно:

**1. RPC Pools (рекомендуется):**
- **Triton by Mango Markets** - $300-500/месяц, оптимизирован для MEV
- **Helius** - $150-300/месяц, хороший баланс цена/качество

**2. Аренда узла:**
- Некоторые провайдеры предлагают managed Solana RPC
- $400-800/месяц без головной боли

**3. Кооперативное использование:**
- Найти партнера и разделить расходы
- Запускать несколько ботов на одном узле

---

## ⚖️ ВЫВОД

### ТЛ;ДР:

**Для новичков:**
❌ **НЕ рекомендуется** начинать со своего узла
✅ Используйте Helius ($150-300/мес) для старта

**Для опытных с бюджетом:**
✅ Свой узел дает **полный контроль** и **минимальную латентность**
✅ ROI 6-12 месяцев при активном использовании
✅ Обязательно нужны **технические навыки**

**Минимальные инвестиции:**
- Bare metal: $200-400/месяц
- Время на настройку: 1-2 дня
- Время синхронизации: 2-3 дня

---

**Вопросы? Напишите в Discord: https://discord.gg/rCBZy4ZKZD**
