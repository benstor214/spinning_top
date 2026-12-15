# **************************************************************************** #
#                                                                              #
#                                                         :::      ::::::::    #
#    Dockerfile                                         :+:      :+:    :+:    #
#                                                     +:+ +:+         +:+      #
#    By: bstorck <marvin@42.fr>                     +#+  +:+       +#+         #
#                                                 +#+#+#+#+#+   +#+            #
#    Created: 2026/12/01 01:42:48 by bstorck           #+#    #+#              #
#    Updated: 2026/12/01 01:42:49 by bstorck          ###   ########.fr        #
#                                                                              #
# **************************************************************************** #

FROM debian:bookworm

ARG MYSQL_PORT=3306
EXPOSE ${MYSQL_PORT}

RUN apt-get update && apt-get install -y --no-install-recommends \
	mariadb-server \
	&& rm -rf /var/lib/apt/lists/* \
	&& rm -rf /var/lib/mysql \
	&& mkdir -p /run/mysqld /var/lib/mysql \
	&& chown -R mysql:mysql /run/mysqld /var/lib/mysql \
	&& sed -i 's/bind-address\s*=\s*127.0.0.1/bind-address = 0.0.0.0/' \
		/etc/mysql/mariadb.conf.d/50-server.cnf

COPY conf/my.cnf /etc/mysql/conf.d/my.cnf
COPY tools/mariadb.sh /usr/local/bin/mariadb.sh

RUN chmod +x /usr/local/bin/mariadb.sh

ENTRYPOINT ["/usr/local/bin/mariadb.sh"]
