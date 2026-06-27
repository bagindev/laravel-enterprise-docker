# =============================================================================
# Dockerfile — PHP 8.2-FPM for Laravel Production
# Features:
#   - PHP extensions: pdo_mysql, mbstring, zip, gd, exif, pcntl, bcmath, redis
#   - Composer (latest)
#   - Node.js (for npm / asset compilation)
#   - Optimized for AWS ECS / Docker production environment
# =============================================================================

FROM php:8.2-fpm

# --- OS Dependencies ----------------------------------------------------------
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libzip-dev \
    libonig-dev \
    libxml2-dev \
    zip unzip curl git vim \
    jpegoptim optipng pngquant gifsicle \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# --- PHP Extensions ----------------------------------------------------------
RUN docker-php-ext-configure gd \
    --with-freetype \
    --with-jpeg \
  && docker-php-ext-install \
    pdo_mysql \
    mbstring \
    zip \
    exif \
    pcntl \
    bcmath \
    gd \
    opcache

# --- Redis Extension (via PECL) ----------------------------------------------
RUN pecl install redis \
  && docker-php-ext-enable redis

# --- PHP OPcache Tuning ------------------------------------------------------
RUN { \
    echo 'opcache.enable=1'; \
    echo 'opcache.revalidate_freq=0'; \
    echo 'opcache.validate_timestamps=0'; \
    echo 'opcache.max_accelerated_files=10000'; \
    echo 'opcache.memory_consumption=192'; \
    echo 'opcache.interned_strings_buffer=16'; \
    echo 'opcache.fast_shutdown=1'; \
} > /usr/local/etc/php/conf.d/opcache.ini

# --- PHP-FPM: Listen on all interfaces (required for Nginx in separate container)
RUN sed -i 's|^listen = .*|listen = 9000|' /usr/local/etc/php-fpm.d/www.conf

# --- Composer ----------------------------------------------------------------
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# --- Node.js (LTS) for npm asset build ---------------------------------------
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
  && apt-get install -y nodejs \
  && npm install -g npm@latest

# --- Working Directory -------------------------------------------------------
WORKDIR /var/www

# --- Copy Application Source -------------------------------------------------
COPY . /var/www

# --- Install PHP Dependencies ------------------------------------------------
RUN composer install \
    --no-interaction \
    --no-dev \
    --optimize-autoloader \
    --prefer-dist

# --- Permissions -------------------------------------------------------------
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache \
  && chmod -R 775 /var/www/storage /var/www/bootstrap/cache

# --- Expose PHP-FPM Port -----------------------------------------------------
EXPOSE 9000

CMD ["php-fpm"]
