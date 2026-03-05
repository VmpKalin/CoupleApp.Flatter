# Docker Compose — Raspberry Pi Deploy

## Структура файлів на Raspberry Pi

```
~/couples-app/
├── docker-compose.yml
├── docker-compose.prod.yml
├── .env
├── nginx/
│   └── nginx.conf
└── api/
    └── (збілджений образ або Dockerfile)
```

---

## docker-compose.yml (base)

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:16-alpine
    container_name: couples-postgres
    restart: unless-stopped
    environment:
      POSTGRES_DB: ${POSTGRES_DB}
      POSTGRES_USER: ${POSTGRES_USER}
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "127.0.0.1:5432:5432"   # тільки localhost, не назовні
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U ${POSTGRES_USER}"]
      interval: 10s
      timeout: 5s
      retries: 5

  api:
    image: couples-api:latest
    container_name: couples-api
    restart: unless-stopped
    depends_on:
      postgres:
        condition: service_healthy
    ports:
      - "5000:8080"
    environment:
      - ASPNETCORE_ENVIRONMENT=Production
      - ConnectionStrings__Default=Host=postgres;Database=${POSTGRES_DB};Username=${POSTGRES_USER};Password=${POSTGRES_PASSWORD}
      - Jwt__Secret=${JWT_SECRET}
      - Jwt__Issuer=CouplesApp
      - Jwt__Audience=CouplesApp
      - Anthropic__ApiKey=${ANTHROPIC_API_KEY}
    volumes:
      - ./firebase-service-account.json:/app/firebase-service-account.json:ro
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8080/health"]
      interval: 30s
      timeout: 10s
      retries: 3

volumes:
  postgres_data:
```

---

## .env файл

```env
POSTGRES_DB=couples_db
POSTGRES_USER=couples
POSTGRES_PASSWORD=CHANGE_ME_STRONG_PASSWORD

JWT_SECRET=CHANGE_ME_MIN_32_CHARS_RANDOM_STRING

ANTHROPIC_API_KEY=sk-ant-...
```

---

## Dockerfile для .NET API

```dockerfile
# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Копіюємо csproj files для cache layer
COPY ["CouplesApp.API/CouplesApp.API.csproj", "CouplesApp.API/"]
COPY ["CouplesApp.Application/CouplesApp.Application.csproj", "CouplesApp.Application/"]
COPY ["CouplesApp.Domain/CouplesApp.Domain.csproj", "CouplesApp.Domain/"]
COPY ["CouplesApp.Infrastructure/CouplesApp.Infrastructure.csproj", "CouplesApp.Infrastructure/"]

RUN dotnet restore "CouplesApp.API/CouplesApp.API.csproj"

# Копіюємо всі файли і білдимо
COPY . .
WORKDIR "/src/CouplesApp.API"
RUN dotnet publish "CouplesApp.API.csproj" -c Release -o /app/publish

# Runtime stage — ARM64 для Raspberry Pi
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
EXPOSE 8080

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "CouplesApp.API.dll"]
```

> ⚠️ **Важливо для Raspberry Pi (ARM64):**
> Якщо білдиш на Mac/Windows x86, потрібен cross-compile:
> ```bash
> docker buildx build --platform linux/arm64 -t couples-api:latest .
> ```

---

## Деплой скрипт

```bash
#!/bin/bash
# deploy.sh — запускати на dev машині

set -e

RASPI_HOST="pi@raspberry.local"   # або IP
APP_DIR="~/couples-app"

echo "🔨 Building API image for ARM64..."
docker buildx build \
  --platform linux/arm64 \
  -t couples-api:latest \
  --output type=docker \
  ./backend

echo "📦 Saving image..."
docker save couples-api:latest | gzip > couples-api.tar.gz

echo "🚀 Uploading to Raspberry Pi..."
scp couples-api.tar.gz $RASPI_HOST:$APP_DIR/
scp docker-compose.yml $RASPI_HOST:$APP_DIR/

echo "🔄 Restarting on Raspberry Pi..."
ssh $RASPI_HOST "
  cd $APP_DIR
  docker load < couples-api.tar.gz
  docker compose pull postgres
  docker compose up -d
  docker compose ps
"

echo "✅ Deploy complete!"
rm couples-api.tar.gz
```

---

## Database Migrations

```bash
# Перший запуск — застосувати міграції
ssh pi@raspberry.local
cd ~/couples-app
docker compose exec api dotnet CouplesApp.API.dll --migrate
```

Або додай auto-migration в `Program.cs`:
```csharp
// Program.cs — запускати міграції при старті
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await db.Database.MigrateAsync();
}
```

---

## Корисні команди

```bash
# Логи API
docker compose logs -f api

# Логи postgres
docker compose logs -f postgres

# Зайти в postgres
docker compose exec postgres psql -U couples couples_db

# Перезапустити тільки API (після нового деплою)
docker compose restart api

# Статус
docker compose ps

# Зупинити все
docker compose down

# Зупинити і видалити дані (обережно!)
docker compose down -v
```

---

## Cloudflare Tunnel (нагадування)

Після того як API піднято на порту 5000:
```bash
# Налаштувати тунель на Raspberry Pi
cloudflared tunnel route dns couples-app api.yourdomain.com

# В config.yml cloudflared:
ingress:
  - hostname: api.yourdomain.com
    service: http://localhost:5000
  - service: http_status:404
```

Flutter app буде звертатись до `https://api.yourdomain.com/api/...`
