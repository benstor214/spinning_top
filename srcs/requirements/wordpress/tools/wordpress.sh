#!/bin/bash
set -euo pipefail

: "${DOMAIN_NAME:?DOMAIN_NAME is not set}"
: "${MYSQL_USER:?MYSQL_USER is not set}"
: "${MYSQL_PORT:?MYSQL_PORT is not set}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is not set}"
: "${WP_USER:?WP_USER is not set}"
: "${WP_PORT:?WP_PORT is not set}"

DB_PASSWORD=$(tr -d '\n' < /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(tr -d '\n' < /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(tr -d '\n' < /run/secrets/wp_user_password)

if echo "${WP_ADMIN_USER}" | grep -qi "admin"; then
	echo "Denied: wordpress superuser must not contain 'admin'." >&2
	exit 1
fi

if [ "${WP_USER}" = "${WP_ADMIN_USER}" ]; then
	echo "Denied: user must differ from super user." >&2
	exit 1
fi

case "${WP_PORT}" in
	''|*[!0-9]*) echo 'WP_PORT must be numeric' >&2; exit 1 ;;
esac
if [ "${WP_PORT}" -lt 1 ] || [ "${WP_PORT}" -gt 65535 ]; then
	echo 'WP_PORT must be between 1 and 65535' >&2
	exit 1
fi

# Apply the configured port to php-fpm before starting it
sed -i "s/^listen.*/listen = 0.0.0.0:${WP_PORT}/" /etc/php/8.2/fpm/pool.d/www.conf
grep -q "^listen = 0.0.0.0:${WP_PORT}\$" /etc/php/8.2/fpm/pool.d/www.conf || { echo "Failed to set listen port to ${WP_PORT}" >&2; exit 1; }

# Store ${DB_PASSWORD} in a tmp file for security reasons
MYSQL_CNF=$(umask 077; mktemp) || exit 1
cleanup() {
	rm -f "$MYSQL_CNF"
	unset MYSQL_CNF
}
trap cleanup EXIT
printf '[client]\npassword=%s\n' "${DB_PASSWORD}" > "$MYSQL_CNF"

wait_for() {
	local attempts=30
	until "$@" >/dev/null 2>&1; do
		attempts=$((attempts - 1))
		if [ "${attempts}" -le 0 ]; then
			echo "Error: timed out waiting for MariaDB." >&2
			exit 1
		fi
		sleep 2
	done
}

#wait_for env MYSQL_PWD="${DB_PASSWORD}" mysqladmin ping -h mariadb -P "${MYSQL_PORT}" -u "${MYSQL_USER}" --silent
wait_for mysqladmin --defaults-extra-file="$MYSQL_CNF" ping -h mariadb -P "${MYSQL_PORT}" -u "${MYSQL_USER}" --silent

#wait_for env MYSQL_PWD="${DB_PASSWORD}" mysql -h mariadb -P "${MYSQL_PORT}" -u "${MYSQL_USER}" wordpress -e "SELECT 1"
wait_for mysql --defaults-extra-file="$MYSQL_CNF" -h mariadb -P "${MYSQL_PORT}" -u "${MYSQL_USER}" wordpress -e "SELECT 1"

cleanup
trap - EXIT

# Run WP-CLI as www-data.
WP_PATH="/var/www/html"
wp_as_www() {
	runuser -u www-data -- wp --path="${WP_PATH}" "$@"
}

# Ownership must be set before www-data writes into the directory
chown -R www-data:www-data "${WP_PATH}"

if ! wp_as_www core is-installed 2>/dev/null; then
	if [ ! -f "${WP_PATH}/wp-settings.php" ]; then
		wp_as_www core download
	fi

	if [ ! -f "${WP_PATH}/wp-config.php" ]; then
		wp_as_www config create \
			--dbname=wordpress \
			--dbuser="${MYSQL_USER}" \
			--dbpass="${DB_PASSWORD}" \
			--dbhost="mariadb:${MYSQL_PORT}"
	fi

	wp_as_www core install \
		--url="https://${DOMAIN_NAME}" \
		--title="inception" \
		--admin_user="${WP_ADMIN_USER}" \
		--admin_password="${WP_ADMIN_PASSWORD}" \
		--admin_email="admin@${DOMAIN_NAME}" \
		--skip-email
else
	echo "Skipped: WordPress already installed."
fi

unset DB_PASSWORD WP_ADMIN_PASSWORD

if ! wp_as_www user get "${WP_USER}" >/dev/null 2>&1; then
	wp_as_www user create \
		"${WP_USER}" "user@${DOMAIN_NAME}" \
		--role=author \
		--user_pass="${WP_USER_PASSWORD}"
else
	echo "Skipped: Regular user already created."
fi

unset WP_USER_PASSWORD

echo "Success. Starting php-fpm."
exec php-fpm8.2 -F
