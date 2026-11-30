FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    php8.2-fpm \
    php8.2-cli \
    php8.2-mysql \
    php8.2-curl \
    php8.2-gd \
    wget \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# WP-CLI, used to install and configure WordPress
RUN wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/setup_wp.sh /usr/local/bin/setup_wp.sh

RUN chmod +x /usr/local/bin/setup_wp.sh \
    && mkdir -p /var/www/html /run/php \
    && chown -R www-data:www-data /var/www/html

# Port used by php-fpm, reachable by NGINX over the Docker network only
EXPOSE 9000

# Runs the setup script at container start, which ends by starting php-fpm
ENTRYPOINT ["/usr/local/bin/setup_wp.sh"]
