# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Dockerfile                                         :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: bstorck <marvin@42.fr>                     +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/01 01:43:29 by bstorck           #+#    #+#              #
#    Updated: 2026/12/01 01:43:30 by bstorck          ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

FROM debian:bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
	ca-certificates \
	wget \
	php8.2-gd \
	php8.2-cli \
	php8.2-fpm \
	php8.2-curl \
	php8.2-mysql \
	default-mysql-client \
	&& rm -rf /var/lib/apt/lists/*

# WP-CLI, used to install and configure WordPress
# RUN wget -q https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
# 	&& chmod +x wp-cli.phar \
# 	&& mv wp-cli.phar /usr/local/bin/wp
ARG WP_CLI_VERSION=2.12.0
ARG WP_CLI_SHA512=be928f6b8ca1e8dfb9d2f4b75a13aa4aee0896f8a9a0a1c45cd5d2c98605e6172e6d014dda2e27f88c98befc16c040cbb2bd1bfa121510ea5cdf5f6a30fe8832

RUN wget -q -O /tmp/wp-cli.phar "https://github.com/wp-cli/wp-cli/releases/download/v${WP_CLI_VERSION}/wp-cli-${WP_CLI_VERSION}.phar" \
	&& echo "${WP_CLI_SHA512}  /tmp/wp-cli.phar" | sha512sum -c - \
	&& install -m 0755 /tmp/wp-cli.phar /usr/local/bin/wp \
	&& rm -f /tmp/wp-cli.phar

COPY conf/www.conf /etc/php/8.2/fpm/pool.d/www.conf
COPY tools/wordpress.sh /usr/local/bin/wordpress.sh

RUN chmod +x /usr/local/bin/wordpress.sh \
	&& mkdir -p /var/www/html /run/php \
	&& chown -R www-data:www-data /var/www/html

# Port used by php-fpm, reachable by NGINX over the Docker network only
EXPOSE 9000

# Runs the setup script at container start, which ends by starting php-fpm
ENTRYPOINT ["/usr/local/bin/wordpress.sh"]
