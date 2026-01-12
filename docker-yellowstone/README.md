# 🐳 Docker развертывание Solana RPC + Yellowstone gRPC

> ⚠️ **ЭКСПЕРИМЕНТАЛЬНО:** Docker вариант проще в настройке, но может иметь **худшую производительность** чем native установка.

---

## 📋 БЫСТРЫЙ СТАРТ

### 1. Подготовка

```bash
# Перейти в директорию
cd docker-yellowstone

# Создать необходимые директории
mkdir -p data/{ledger,accounts,snapshots}
mkdir -p config
mkdir -p plugins

# Установить Docker и Docker Compose (если еще нет)
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo apt install docker-compose -y
```

### 2. Собрать Yellowstone плагин

```bash
# Клонировать репозиторий Yellowstone
cd /tmp
git clone https://github.com/rpcpool/yellowstone-grpc.git
cd yellowstone-grpc

# Собрать плагин
cargo build --release --bin yellowstone-grpc-geyser

# Скопировать в директорию plugins
cp target/release/libyellowstone_grpc_geyser.so \
   ~/rust-mev-bot-shared/docker-yellowstone/plugins/

cd ~/rust-mev-bot-shared/docker-yellowstone
```

### 3. Создать конфигурацию

```bash
# Создать validator keypair
solana-keygen new --outfile config/validator-keypair.json --no-bip39-passphrase

# Создать конфиг Yellowstone
cat > config/yellowstone-grpc-config.json <<'EOF'
{
  "libpath": "/plugins/libyellowstone_grpc_geyser.so",
  "log": {
    "level": "info"
  },
  "grpc": {
    "address": "0.0.0.0:10000",
    "max_decoding_message_size": "134217728",
    "channel_capacity": "100000",
    "unary_concurrency_limit": 100
  },
  "prometheus": {
    "address": "0.0.0.0:9090"
  },
  "block_fail_action": "log"
}
EOF
```

### 4. Запустить

```bash
# Запустить контейнер
docker-compose up -d

# Следить за логами
docker-compose logs -f solana-rpc

# Первая синхронизация займет 24-72 часа!
```

### 5. Проверить статус

```bash
# Проверить здоровье RPC
curl http://localhost:8899 -X POST -H "Content-Type: application/json" -d '
{
  "jsonrpc": "2.0",
  "id": 1,
  "method": "getHealth"
}'

# Проверить текущий слот (должен расти)
solana slot -u http://localhost:8899

# Проверить gRPC (требует grpcurl)
grpcurl -plaintext localhost:10000 list
```

---

## ⚠️ ОГРАНИЧЕНИЯ DOCKER

### Проблемы производительности:

1. **Сетевая латентность:** Docker networking добавляет ~1-5ms
2. **Disk I/O:** Может быть медленнее на 10-20%
3. **CPU:** Небольшой overhead на виртуализацию

### Рекомендации:

- Использовать `--network=host` для минимальной латентности
- Монтировать volumes напрямую к физическим дискам
- Отключить swap
- Использовать Docker в production mode

---

## 🔧 ОПТИМИЗАЦИЯ

### Использовать host network:

В `docker-compose.yml` изменить:

```yaml
services:
  solana-rpc:
    network_mode: "host"  # Вместо networks
    # Удалить ports: секцию
```

### Прямой доступ к NVMe:

```yaml
volumes:
  - /mnt/nvme1/ledger:/ledger
  - /mnt/nvme2/accounts:/accounts
```

---

## 📊 МОНИТОРИНГ

```bash
# Использование ресурсов
docker stats solana-rpc

# Логи
docker-compose logs -f --tail=100

# Проверить синхронизацию
docker exec solana-rpc solana catchup --our-localhost
```

---

## 🛑 ОСТАНОВКА И ПЕРЕЗАПУСК

```bash
# Остановить
docker-compose down

# Перезапустить
docker-compose restart

# Обновить образ
docker-compose pull
docker-compose up -d
```

---

## 💡 АЛЬТЕРНАТИВА: ИСПОЛЬЗУЙТЕ NATIVE УСТАНОВКУ

Для production MEV бота **рекомендуется native установка**:

См. [YELLOWSTONE_SETUP.md](../YELLOWSTONE_SETUP.md) для полной инструкции.

**Почему?**
- На 20-30% выше производительность
- Меньше латентность
- Проще отладка
- Лучше контроль над ресурсами
