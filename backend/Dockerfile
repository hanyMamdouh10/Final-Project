FROM php:8.4-cli
RUN apt-get update && apt-get install -y \
    git curl zip unzip libssl-dev pkg-config \
    && pecl install mongodb \
    && docker-php-ext-enable mongodb \
    && apt-get clean

# إعدادات رفع الملفات (PDF حتى 200MB)
RUN { \
    echo 'upload_max_filesize = 200M'; \
    echo 'post_max_size = 200M'; \
    echo 'max_file_uploads = 20'; \
    echo 'memory_limit = 512M'; \
    echo 'max_execution_time = 0'; \
    echo 'max_input_time = 0'; \
} > /usr/local/etc/php/conf.d/uploads.ini

COPY --from=composer:latest /usr/bin/composer /usr/bin/composer
WORKDIR /var/www/html
COPY . .
RUN rm -f .env bootstrap/cache/*.php
RUN composer install --no-dev --optimize-autoloader --no-interaction
RUN mkdir -p storage/logs storage/framework/cache \
    storage/framework/sessions storage/framework/views \
    && chmod -R 775 storage bootstrap/cache
EXPOSE 8000
CMD ["php", "artisan", "serve", "--host=0.0.0.0", "--port=8000"]
