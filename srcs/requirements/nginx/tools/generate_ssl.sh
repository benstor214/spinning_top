#!/bin/bash
set -e

: "${DOMAIN_NAME:?DOMAIN_NAME is not set}"

SSL_DIR="/etc/nginx/ssl"
mkdir -p "${SSL_DIR}"

if [ ! -f "${SSL_DIR}/inception.crt" ] || [ ! -f "${SSL_DIR}/inception.key" ]; then
    echo "Generating SSL certificate..."
    openssl req -x509 -nodes \
        -newkey rsa:2048 \
        -keyout "${SSL_DIR}/inception.key" \
        -out    "${SSL_DIR}/inception.crt" \
        -days   365 \
        -subj   "/C=FR/ST=IDF/L=Paris/O=42/CN=${DOMAIN_NAME}" \
        -addext "subjectAltName=DNS:${DOMAIN_NAME}"
    chmod 600 "${SSL_DIR}/inception.key"
    echo "Certificate was generated."
fi

echo "Starting NGINX..."
exec nginx -g "daemon off;"
