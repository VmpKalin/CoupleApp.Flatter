# Docker Compose — Raspberry Pi Deploy

## File structure on the Raspberry Pi

```
~/couples-app/
├── docker-compose.yml
├── docker-compose.prod.yml
├── .env
├── nginx/
│   └── nginx.conf
└── api/
    └── (built image or Dockerfile)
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
      - "127.0.0.1:5432:5432"   # localhost only, not exposed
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

## .env file

```env
POSTGRES_DB=couples_db
POSTGRES_USER=couples
POSTGRES_PASSWORD=CHANGE_ME_STRONG_PASSWORD

JWT_SECRET=CHANGE_ME_MIN_32_CHARS_RANDOM_STRING

ANTHROPIC_API_KEY=sk-ant-...
```

---

## Dockerfile for the .NET API

```dockerfile
# Build stage
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

# Copy csproj files for the cache layer
COPY ["CouplesApp.API/CouplesApp.API.csproj", "CouplesApp.API/"]
COPY ["CouplesApp.Application/CouplesApp.Application.csproj", "CouplesApp.Application/"]
COPY ["CouplesApp.Domain/CouplesApp.Domain.csproj", "CouplesApp.Domain/"]
COPY ["CouplesApp.Infrastructure/CouplesApp.Infrastructure.csproj", "CouplesApp.Infrastructure/"]

RUN dotnet restore "CouplesApp.API/CouplesApp.API.csproj"

# Copy all files and build
COPY . .
WORKDIR "/src/CouplesApp.API"
RUN dotnet publish "CouplesApp.API.csproj" -c Release -o /app/publish

# Runtime stage — ARM64 for Raspberry Pi
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS runtime
WORKDIR /app
EXPOSE 8080

COPY --from=build /app/publish .
ENTRYPOINT ["dotnet", "CouplesApp.API.dll"]
```

> ⚠️ **Important for Raspberry Pi (ARM64):**
> If you build on Mac/Windows x86, you need a cross-compile:
> ```bash
> docker buildx build --platform linux/arm64 -t couples-api:latest .
> ```

---

## Deploy script

```bash
#!/bin/bash
# deploy.sh — run on the dev machine

set -e

RASPI_HOST="pi@raspberry.local"   # or IP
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
# First run — apply migrations
ssh pi@raspberry.local
cd ~/couples-app
docker compose exec api dotnet CouplesApp.API.dll --migrate
```

Or add auto-migration in `Program.cs`:
```csharp
// Program.cs — запускати міграції при старті
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    await db.Database.MigrateAsync();
}
```

---

## Useful commands

```bash
# API logs
docker compose logs -f api

# postgres logs
docker compose logs -f postgres

# Enter postgres
docker compose exec postgres psql -U couples couples_db

# Restart only the API (after a new deploy)
docker compose restart api

# Status
docker compose ps

# Stop everything
docker compose down

# Stop and delete data (careful!)
docker compose down -v
```

---

## Cloudflare Tunnel (reminder)

After the API is up on port 5000:
```bash
# Set up the tunnel on the Raspberry Pi
cloudflared tunnel route dns couples-app api.yourdomain.com

# In cloudflared's config.yml:
ingress:
  - hostname: api.yourdomain.com
    service: http://localhost:5000
  - service: http_status:404
```

The Flutter app will call `https://api.yourdomain.com/api/...`
