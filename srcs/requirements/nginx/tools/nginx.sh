#!/bin/bash
set -eu

: "${DOMAIN_NAME:?DOMAIN_NAME is not set}"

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
	chmod 600 "${SSL_DIR}/inception.key"
fi

exec nginx -g "daemon off;"
