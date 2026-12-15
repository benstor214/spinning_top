#!/bin/bash
set -eu

: "${DOMAIN_NAME:?DOMAIN_NAME is not set}"
: "${WP_PORT:?WP_PORT is not set}"

case "${WP_PORT}" in
	''|*[!0-9]*) echo 'WP_PORT must be numeric' >&2; exit 1 ;;
esac
if [ "${WP_PORT}" -lt 1 ] || [ "${WP_PORT}" -gt 65535 ]; then
	echo 'WP_PORT must be between 1 and 65535' >&2
	exit 1
fi

#sed -i "s/set \$upstream wordpress:[0-9]*;/set \$upstream wordpress:${WP_PORT};/" /etc/nginx/sites-available/inception
sed -i "s/set \$upstream.*;/set \$upstream wordpress:${WP_PORT};/" /etc/nginx/sites-available/inception
grep -q "set \$upstream wordpress:${WP_PORT};" /etc/nginx/sites-available/inception || { echo 'Failed to set upstream port' >&2; exit 1; }

CERTIFICATES="/etc/nginx/ssl"
mkdir -p "${CERTIFICATES}"

if [ ! -f "${CERTIFICATES}/inception.crt" ] || [ ! -f "${CERTIFICATES}/inception.key" ]; then
	openssl req -x509 -nodes \
		-newkey	rsa:2048 \
		-keyout	"${CERTIFICATES}/inception.key" \
		-out	"${CERTIFICATES}/inception.crt" \
		-subj	"/C=FR/ST=IDF/L=Paris/O=42/CN=${DOMAIN_NAME}" \
		-addext	"subjectAltName=DNS:${DOMAIN_NAME}" \
		-days	365
	chmod 600 "${CERTIFICATES}/inception.key"
fi

nginx -t || { echo 'nginx configuration test failed' >&2; exit 1; }

exec nginx -g "daemon off;"
