#!/bin/bash
set -e

: "${MYSQL_USER:?MYSQL_USER is not set}"
: "${MYSQL_DATABASE:?MYSQL_DATABASE is not set}"
: "${DOMAIN_NAME:?DOMAIN_NAME is not set}"
: "${WP_ADMIN_USER:?WP_ADMIN_USER is not set}"
: "${WP_USER:?WP_USER is not set}"

DB_PASSWORD=$(cat /run/secrets/db_password)
WP_ADMIN_PASSWORD=$(cat /run/secrets/wp_admin_password)
WP_USER_PASSWORD=$(cat /run/secrets/wp_user_password)

if echo "${WP_ADMIN_USER}" | grep -qi "admin"; then
    echo "Error: WP_ADMIN_USER ('${WP_ADMIN_USER}') must not contain 'admin'." >&2
    exit 1
fi

if [ "${WP_USER}" = "${WP_ADMIN_USER}" ]; then
    echo "Error: WP_USER must differ from WP_ADMIN_USER." >&2
    exit 1
fi

WP_PATH="/var/www/html"

# Run WP-CLI as www-data. printf %q quotes each argument safely.
wp_as_www() {
    su -s /bin/sh www-data -c "cd ${WP_PATH} && wp $(printf '%q ' "$@")"
}

echo "Waiting for MariaDB..."
until mysqladmin ping -h mariadb --silent 2>/dev/null; do
    sleep 2
done
until MYSQL_PWD="${DB_PASSWORD}" mysql -h mariadb -u "${MYSQL_USER}" "${MYSQL_DATABASE}" -e "SELECT 1" >/dev/null 2>&1; do
    sleep 2
done
echo "MariaDB is ready."

# Ownership must be set before www-data writes into the directory
chown -R www-data:www-data "${WP_PATH}"

if ! wp_as_www core is-installed 2>/dev/null; then
    if [ ! -f "${WP_PATH}/wp-settings.php" ]; then
        echo "Downloading WordPress..."
        wp_as_www core download
    fi

    echo "Creating wp-config.php..."
    wp_as_www config create \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${DB_PASSWORD}" \
        --dbhost=mariadb

    echo "Installing WordPress..."
    wp_as_www core install \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="admin@${DOMAIN_NAME}" \
        --skip-email

    echo "Creating a regular user..."
    wp_as_www user create \
        "${WP_USER}" "user@${DOMAIN_NAME}" \
        --role=author \
        --user_pass="${WP_USER_PASSWORD}"

    echo "WordPress setup complete."
else
    echo "WordPress already installed, skipping."
fi

echo "Starting php-fpm..."
exec php-fpm8.2 -F
