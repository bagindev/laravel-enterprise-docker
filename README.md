# 🐳 Laravel Enterprise Docker

> A production-ready Docker boilerplate for deploying large-scale Laravel applications.  
> Used as the infrastructure foundation for enterprise projects across **multiple provinces** serving **100+ distributors** and **millions of agricultural data records**.

---

## 🏗️ Stack

| Service | Image | Role |
|---|---|---|
| **PHP-FPM** | `php:8.2-fpm` | Application server |
| **Nginx** | `nginx:1.25-alpine` | Web server / reverse proxy |
| **MySQL** | `mysql:8.0` | Primary relational database |
| **Redis** | `redis:7-alpine` | Session, cache & queue driver |
| **Elasticsearch** | `7.17.28` | Full-text search engine |

---

## 📂 Project Structure

```
laravel-enterprise-docker/
├── Dockerfile                  # PHP-FPM app image
├── docker-compose.yml          # All services orchestration
├── .env.example                # Environment variables template
├── nginx/
│   └── default.conf            # Nginx server block for Laravel
└── config/
    ├── php/
    │   └── local.ini           # PHP upload/memory/timezone tuning
    └── mysql/
        └── my.cnf              # MySQL charset & performance tuning
```

---

## 🚀 Quick Start

```bash
# 1. Clone this boilerplate into your Laravel project root
git clone https://github.com/your-username/laravel-enterprise-docker.git .

# 2. Copy and configure environment
cp .env.example .env

# 3. Build and start all containers
docker-compose up -d --build

# 4. Install Laravel dependencies
docker-compose exec app composer install

# 5. Generate application key
docker-compose exec app php artisan key:generate

# 6. Run database migrations
docker-compose exec app php artisan migrate --force
```

---

## ⚙️ Configuration Highlights

### PHP-FPM (`Dockerfile`)
- Installs critical extensions: `pdo_mysql`, `redis`, `gd`, `zip`, `bcmath`, `pcntl`, `opcache`
- Includes `curl-impersonate-chrome` for sites protected by Cloudflare WAF
- Composer & Node.js pre-installed for asset compilation
- OPcache tuned for production (`validate_timestamps=0`)
- PHP-FPM configured to listen on `0.0.0.0:9000` for cross-container access

### Nginx (`nginx/default.conf`)
- Proxies PHP requests to `app:9000` (PHP-FPM container)
- Static asset caching: 1-year `Cache-Control: immutable`
- Blocks access to `.env`, `artisan`, `composer.lock` files
- Gzip compression enabled
- Security headers: `X-Frame-Options`, `X-XSS-Protection`, `X-Content-Type-Options`

### MySQL (`config/mysql/my.cnf`)
- `utf8mb4` charset for full Unicode & emoji support
- InnoDB buffer pool: 256MB
- Slow query log enabled (threshold: 1s) for performance monitoring

### Redis
- Persistence enabled (`appendonly yes`)
- Memory limit: 256MB with `allkeys-lru` eviction policy

### Elasticsearch
- Single-node mode (suitable for staging/production single-instance)
- JVM heap: 512MB (adjustable via `ES_JAVA_OPTS`)
- Security disabled for internal network use (enable for public exposure)

---

## 🌐 AWS ECS Deployment

This stack is designed to be **ECS-ready** with minimal changes:

1. **Push image to ECR:**
   ```bash
   aws ecr get-login-password | docker login --username AWS --password-stdin <account>.dkr.ecr.<region>.amazonaws.com
   docker build -t your-org/laravel-app .
   docker tag your-org/laravel-app:latest <ecr-uri>:latest
   docker push <ecr-uri>:latest
   ```

2. **Replace service dependencies:**
   - `mysql` → Amazon RDS (MySQL-compatible)
   - `redis` → Amazon ElastiCache
   - `elasticsearch` → Amazon OpenSearch Service (or self-managed on EC2)

3. **Environment variables** are injected via ECS Task Definition or AWS Secrets Manager.

---

## 🔄 Useful Commands

```bash
# View logs
docker-compose logs -f app
docker-compose logs -f webserver

# Enter app container
docker-compose exec app bash

# Run Laravel artisan
docker-compose exec app php artisan queue:work
docker-compose exec app php artisan schedule:run

# Rebuild specific service
docker-compose up -d --build app

# Stop all services
docker-compose down

# Stop and remove volumes (clean slate)
docker-compose down -v
```

---

## 📋 Requirements

- Docker >= 24.0
- Docker Compose >= 2.0
- 2GB RAM minimum (4GB recommended for Elasticsearch)

---

## 📄 License

MIT License — free to use as a boilerplate for your own projects.

---

> **Context:** This boilerplate was extracted and generalized from a production enterprise system handling fertilizer subsidy distribution data for multiple Indonesian provinces, deployed on AWS ECS with Amazon RDS and managed via CI/CD pipeline.
