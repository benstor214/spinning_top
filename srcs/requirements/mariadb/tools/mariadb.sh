#!/bin/bash
set -euo pipefail

: "${MYSQL_USER:?MYSQL_USER is not set}"
: "${MYSQL_PORT:?MYSQL_PORT is not set}"

DB_PASSWORD=$(tr -d '\n' < /run/secrets/db_password)
DB_ROOT_PASSWORD=$(tr -d '\n' < /run/secrets/db_root_password)

validate_identifier() {
	local name="$1" label="$2"
	if [[ ! "$name" =~ ^[A-Za-z0-9_]{1,32}$ ]]; then
		echo "Denied: $label must be 1-32 characters: letters, digits, or underscores." >&2
		exit 1
	fi
}

validate_password() {
	local pw="$1" label="$2"
	if [[ -z "$pw" ]]; then
		echo "Denied: $label is empty." >&2
		exit 1
	fi
	if [[ "$pw" == *[[:cntrl:]]* ]]; then
		echo "Denied: $label contains control characters." >&2
		exit 1
	fi
	if [[ "$pw" == *[\\\'\"\$\`]* ]]; then
		echo "Denied: $label must not contain backslashes, quotes, dollar signs, or backticks." >&2
		exit 1
	fi
}

validate_identifier "${MYSQL_USER:-}" "MYSQL_USER"
validate_password "${DB_PASSWORD:-}" "DB_PASSWORD"
validate_password "${DB_ROOT_PASSWORD:-}" "DB_ROOT_PASSWORD"

mkdir -p /run/mysqld
chown mysql:mysql /run/mysqld

MARKER=/var/lib/mysql/.inception_initialized

if [ ! -f "$MARKER" ]; then

	USER_DBS=$(find /var/lib/mysql -mindepth 1 -maxdepth 1 -type d \
		! -name mysql ! -name performance_schema ! -name information_schema ! -name sys \
		! -name '.*' | wc -l)

	if [ "$USER_DBS" -gt 0 ]; then
		echo "Found user databases without a marker. Refusing to wipe; fix manually." >&2
		exit 1
	fi

	echo "Clearing any partial data from a previous failed init..."
	find /var/lib/mysql -mindepth 1 -delete

	mariadb-install-db --user=mysql --datadir=/var/lib/mysql

	echo "Now bootstrapping database..."
	mariadbd --user=mysql --bootstrap << EOF
FLUSH PRIVILEGES;
CREATE DATABASE IF NOT EXISTS wordpress;
CREATE USER IF NOT EXISTS '${MYSQL_USER}'@'%' IDENTIFIED BY '${DB_PASSWORD}';
GRANT ALL PRIVILEGES ON wordpress.* TO '${MYSQL_USER}'@'%';
ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASSWORD}';
FLUSH PRIVILEGES;
EOF
	touch "$MARKER"
	echo "Success."
else
	echo "Database already initialized, skipping init."
fi

#exec mariadbd --user=mysql
exec mariadbd --user=mysql --port="${MYSQL_PORT}"
