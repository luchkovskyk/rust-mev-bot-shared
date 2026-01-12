# 🔧 РУКОВОДСТВО ПО ПОЛУЧЕНИЮ НЕОБХОДИМЫХ СЕРВИСОВ

> 📚 **ДОПОЛНИТЕЛЬНЫЕ РУКОВОДСТВА:**
> - [GRPC_COMPARISON.md](./GRPC_COMPARISON.md) - Полное сравнение всех вариантов получения gRPC
> - [YELLOWSTONE_SETUP.md](./YELLOWSTONE_SETUP.md) - Детальное руководство по развертыванию своего узла
> - [docker-yellowstone/](./docker-yellowstone/) - Docker вариант развертывания

## 1️⃣ YELLOWSTONE GRPC

### Что это?
Yellowstone - это gRPC стрим Solana блокчейна в реальном времени. Критичен для MEV бота для получения данных о транзакциях быстрее чем через обычный RPC.

### 🎯 Рекомендация для старта
**Для большинства пользователей рекомендуется использовать Helius** ($150-300/мес). Свой узел имеет смысл только при запуске 5+ ботов. См. [GRPC_COMPARISON.md](./GRPC_COMPARISON.md) для детального сравнения.

---

### Вариант A: Helius (У ВАС УЖЕ ЕСТЬ ДОСТУП!)

**Шаги:**

1. **Перейти в Dashboard:**
   ```
   https://dashboard.helius.dev/
   ```

2. **Найти раздел gRPC:**
   - В боковом меню: "gRPC" или "Yellowstone"
   - Или "API Keys" → "gRPC Endpoints"

3. **Получить данные:**
   ```
   Endpoint: grpc.helius-rpc.com:443
   или
   Endpoint: mainnet.helius-rpc.com:443

   Token: [может требоваться, может не требоваться]
   ```

4. **Альтернативные Helius endpoints:**
   ```
   # Регионы:
   mainnet.helius-rpc.com:443     # Основной
   ams.helius-rpc.com:443         # Амстердам (ВАШ РЕГИОН!)
   ny.helius-rpc.com:443          # Нью-Йорк
   ```

5. **Добавить в config.yaml:**
   ```yaml
   yellowstone_grpc_url: "http://ams.helius-rpc.com:443"
   yellowstone_grpc_token: "ВАШ_API_KEY"  # может не требоваться
   ```

**Поддержка Helius:**
- Discord: https://discord.gg/helius
- Docs: https://docs.helius.dev/
- Email: support@helius.dev

---

### Вариант B: Triton (от Mango Markets)

**Преимущества:**
- Специально оптимизирован для MEV
- Низкая латентность
- Популярен среди арбитражников

**Шаги:**

1. **Перейти на сайт:**
   ```
   https://triton.one/
   ```

2. **Регистрация:**
   - Кликнуть "Get Started" или "Sign Up"
   - Выбрать план (есть бесплатный tier)

3. **Получить доступ:**
   ```
   Endpoint: [будет предоставлен после регистрации]
   Token: [требуется]
   ```

4. **Цены:**
   - Free tier: ограниченный QPS
   - Pro: от $300/месяц

**Контакты:**
- Discord: https://discord.gg/mango-markets
- Telegram: https://t.me/mangomarkets

---

### Вариант C: Shyft

**Преимущества:**
- Доступные цены
- Простая настройка
- Хорошая документация

**Шаги:**

1. **Регистрация:**
   ```
   https://shyft.to/
   ```

2. **Получить API key:**
   - Dashboard → API Keys → Create New Key
   - Выбрать "Mainnet"

3. **gRPC endpoint:**
   ```
   Endpoint: grpc.shyft.to:443
   Token: ВАШ_API_KEY
   ```

**Контакты:**
- Discord: https://discord.gg/shyft
- Docs: https://docs.shyft.to/

---

### Вариант D: Свой Yellowstone узел (Для опытных)

**Требования:**
- Мощный сервер (16+ CPU, 32GB+ RAM)
- 1TB+ NVMe SSD
- Солидный канал (1 Gbit+)

**Ориентировочная стоимость:**
- VPS: $200-500/месяц
- Или bare metal сервер

**Не рекомендуется для начала!**

---

## 2️⃣ JITO UUID (КРИТИЧНО!)

### Что это?
UUID для доступа к Jito Block Engine - системе для отправки MEV bundles. Без этого бот **не сможет делать прибыльные сделки**.

---

### Способ 1: Официальная регистрация (РЕКОМЕНДУЕТСЯ)

**Шаги:**

1. **Перейти на сайт:**
   ```
   https://www.jito.wtf/
   или
   https://jito.network/
   ```

2. **Найти форму регистрации:**
   - "Get Access" или "Request Access"
   - Обычно внизу страницы или в меню

3. **Заполнить форму:**
   ```
   Name: [Ваше имя]
   Email: [Ваш email]
   Company/Project: [MEV Arbitrage Bot / Personal]
   Use Case: "Running MEV arbitrage bot on Solana mainnet"
   Expected QPS: "10-50 bundles/sec"
   Region: "EU (Amsterdam)"
   ```

4. **Ждать одобрения:**
   - Обычно: 1-7 дней
   - Проверяйте email!

5. **Получить UUID:**
   ```
   UUID: xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx
   Rate Limit: 10-100 bundles/sec
   ```

---

### Способ 2: Discord Jito Foundation

**Шаги:**

1. **Присоединиться к Discord:**
   ```
   https://discord.gg/jito
   ```

2. **Найти канал:**
   - `#api-access` или
   - `#block-engine-access`

3. **Запросить доступ:**
   ```
   Сообщение:

   Hi! I'm looking to get access to Jito Block Engine for MEV arbitrage bot.

   Use case: Arbitrage trading bot on Solana mainnet
   Expected volume: 10-50 bundles/sec
   Region: EU (Amsterdam)

   Can you please provide me with a UUID?

   Thank you!
   ```

4. **Дождаться ответа:**
   - Модераторы обычно отвечают в течение 24-72 часов
   - Будьте вежливы и терпеливы!

---

### Способ 3: Через знакомых в комьюнити

Если у вас есть знакомые в Solana/MEV комьюнити, они могут:
- Дать реферал
- Поделиться UUID (осторожно! Rate limits общие)
- Помочь с ускоренной регистрацией

**Где искать:**
- Solana Discord: https://discord.gg/solana
- Jupiter Discord: https://discord.gg/jup
- MEV телеграм группы

---

### ⚠️ ВНИМАНИЕ: Избегайте скамов!

**НЕ ПОКУПАЙТЕ UUID у неизвестных лиц!**

Признаки скама:
- ❌ Просят оплату в криптовалюте
- ❌ "Срочно, только сегодня"
- ❌ Не могут предоставить доказательства работы
- ❌ Подозрительно дешево (<$50)

**Легитимные UUID - БЕСПЛАТНЫЕ от Jito Foundation!**

---

### Конфигурация Jito после получения UUID

```yaml
# В config.yaml

# Ваш регион: Amsterdam (NL)
jito_engine:
  - "NL"      # Амстердам - ВАША ЛОКАЦИЯ!
  - "DE"      # Франкфурт - близко
  - "LND"     # Лондон - близко
  - "IE"      # Ирландия - опционально

# НЕ включайте дальние регионы (Tokyo, NY, SG) - высокая латентность!

random_engine: true  # Распределение по узлам

jito_uuid_config:
  - uuid: "ВАШ_UUID_СЮДА"
    rate_limit: 10    # Начните с того что дали, потом можно увеличить
```

**Тестирование Jito доступа:**

```bash
# Установить jito-cli (опционально)
cargo install jito-cli

# Проверить доступ
curl -X POST https://amsterdam.mainnet.block-engine.jito.wtf/api/v1/bundles \
  -H "Content-Type: application/json" \
  -H "x-jito-uuid: ВАШ_UUID" \
  -d '{"jsonrpc":"2.0","id":1,"method":"getInflightBundleStatuses","params":[[]]}'

# Ожидаемый ответ: JSON с результатом (не ошибка авторизации)
```

---

## 3️⃣ ДОПОЛНИТЕЛЬНЫЕ СЕРВИСЫ (ОПЦИОНАЛЬНО)

### A) Jupiter API Key

**Нужен ли?**
- Обычно НЕТ, если используете локальный Jupiter (metis-binary)
- ДА, если хотите использовать удаленный Jupiter API

**Как получить:**
```
Перейти: https://station.jup.ag/
Зарегистрироваться (connect wallet)
Dashboard → API Keys → Generate Key
```

---

### B) Node1.me (для spam стратегии)

**Когда нужен:**
- Для продвинутой "spam" стратегии
- Массовая отправка транзакций при высокой прибыли

**Регистрация:**
```
https://node1.me/
Sign Up → Get API Key
```

**Цены:**
- Pay-as-you-go: $0.001 за транзакцию
- Subscription: от $50/месяц

---

### C) Astralane (для spam стратегии)

**Аналог Node1.me:**
```
https://astralane.io/
```

**Особенности:**
- Специализация на Solana
- Низкая латентность

---

### D) Прокси / Несколько IP (для масштабирования)

**Когда нужно:**
- Для обхода rate limits RPC
- 16+ IP адресов рекомендуется

**Провайдеры:**

1. **Residential Proxies:**
   - Bright Data: https://brightdata.com/
   - Smartproxy: https://smartproxy.com/
   - Цена: $50-150/месяц

2. **Data Center Proxies:**
   - ProxyRack: https://www.proxyrack.com/
   - Дешевле, но могут блокироваться

3. **Свои VPS с разными IP:**
   - Vultr, DigitalOcean, Linode
   - Создать 5-10 droplets в разных регионах
   - $5-10 за VPS/месяц

**Конфигурация прокси:**
```yaml
proxy_config:
  enable_proxy: true
  proxy_type: "socks5"
  proxy_addrs:
    - "IP1:PORT"
    - "IP2:PORT"
    - "IP3:PORT"
    # ... до 16+
```

---

## 4️⃣ БЮДЖЕТ НА ИНФРАСТРУКТУРУ

### Минимальный старт (ваша конфигурация):

| Сервис | Стоимость/месяц | Статус |
|--------|-----------------|--------|
| VPS (8 CPU, 12GB) | $50-100 | ✅ Есть |
| Helius RPC | $0-100 (зависит от плана) | ✅ Есть |
| Yellowstone gRPC | $0 (включен в Helius?) | ❓ Уточнить |
| Jito UUID | $0 (бесплатно!) | ❌ Получить |
| **ИТОГО** | **$50-200** | |

### Рекомендуемая конфигурация (через 1-2 месяца):

| Сервис | Стоимость/месяц |
|--------|-----------------|
| VPS (16 CPU, 32GB) | $100-200 |
| Helius Pro | $150-300 |
| Прокси (16 IP) | $50-100 |
| Node1/Astralane | $50-100 |
| **ИТОГО** | **$350-700** |

### Ожидаемый ROI:

```
Доход: 1-3 SOL/день = 30-90 SOL/месяц
При SOL = $100: $3,000 - $9,000/месяц
Расходы: $350-700/месяц
Чистая прибыль: $2,300 - $8,300/месяц
```

**Но:** результаты сильно зависят от рынка, конкуренции и вашей оптимизации!

---

## 5️⃣ ЧЕКЛИСТ СЕРВИСОВ

### Перед первым запуском:

- [ ] **Helius RPC**: URL и API key готовы
- [ ] **Yellowstone gRPC**: Endpoint и токен получены
- [ ] **Jito UUID**: UUID получен (критично!)
- [ ] **Кошелек**: Отдельный кошелек создан
- [ ] **Баланс**: Минимум 0.5 SOL на кошельке
- [ ] **VPS**: Сервер готов и доступен

### Для масштабирования (позже):

- [ ] Jupiter API key (опционально)
- [ ] Node1.me API key
- [ ] Astralane API key
- [ ] Прокси / дополнительные IP
- [ ] Мониторинг (Prometheus, Grafana)

---

## 🆘 ПОМОЩЬ

Если возникли проблемы с получением сервисов:

**Helius:**
- Discord: https://discord.gg/helius
- Email: support@helius.dev

**Jito:**
- Discord: https://discord.gg/jito
- Docs: https://jito-labs.gitbook.io/

**Solana:**
- Discord: https://discord.gg/solana
- Forum: https://forum.solana.com/

**MEV Комьюнити:**
- Twitter: #SolanaMEV, #JitoMEV
- Telegram: поиск "Solana MEV" групп

---

## ✅ СЛЕДУЮЩИЕ ШАГИ

После получения всех сервисов:

1. Вернуться к `STARTUP_CHECKLIST.md`
2. Настроить `config.yaml` с реальными учетными данными
3. Запустить первый тестовый прогон
4. Мониторить 24-48 часов
5. Постепенно масштабировать

**Удачи! 🚀**
