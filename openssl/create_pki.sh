#!/bin/sh

# The script is inspired by
# https://stackoverflow.com/questions/7580508/getting-chrome-to-accept-self-signed-localhost-certificate/60516812#60516812
# and
# https://gist.github.com/fntlnz/cf14feb5a46b2eda428e000157447309

# Note. Please see `man x509v3_config` for the details on X509 V3 certificate
# extension configuration that used for the `-addext` option below.

# Note. The script uses the following abbreviations:
# - `ca` - Certificate Authority
# - `csr` - Certificate Signing Request

# Note. In this example, we use December 31, year 9999, time 23:59:59 GMT
# as the expiration date to effectively make certificates never expire.

# Note. Use `rsa:4096` as a `-newkey` argument instead of `ed25519` to generate
# RSA keys.

set -eu
set -o pipefail

create_root_ca_creds() {
    org=$1
    openssl req -x509 -new -sha256 -nodes -not_after 99991231235959Z -newkey ed25519 \
        -subj "/C=US/ST=MA/L=Boston/O=$org/OU=IT/CN=$org.com" \
        -addext "keyUsage = critical, keyCertSign" \
        -addext "basicConstraints = critical, CA:TRUE" \
        -addext "subjectKeyIdentifier = hash" \
        -keyout "$org.key" -out "$org.crt"
}

sign_csr() {
    org=$1
    ca_org=$2

    tmp_file=$(mktemp)
    trap 'rm -f "$tmp_file"' EXIT
    printf "authorityKeyIdentifier = keyid:always,issuer:always\n" > "$tmp_file"

    openssl x509 -req -sha256 -not_after 99991231235959Z -copy_extensions copy -extfile "$tmp_file" \
        -CA "$ca_org.crt" -CAkey "$ca_org.key" -CAcreateserial \
        -in "$org.csr" -out "$org.crt"

    rm "$tmp_file"
    trap - EXIT
}

create_child_ca_creds() {
    child_ca_org=$1
    parent_ca_org=$2

    openssl req -new -nodes -sha256 -newkey ed25519 \
        -subj "/C=US/ST=MA/L=Boston/O=$child_ca_org/OU=IT/CN=$child_ca_org.com" \
        -addext "keyUsage = critical, keyCertSign" \
        -addext "basicConstraints = critical, CA:TRUE" \
        -addext "subjectKeyIdentifier = hash" \
        -keyout "$child_ca_org.key" -out "$child_ca_org.csr"

    sign_csr "$child_ca_org" "$parent_ca_org"
}

create_org_creds() {
    org=$1
    ca_org=$2

    openssl req -new -nodes -sha256 -newkey ed25519 \
        -subj "/C=US/ST=MA/L=Boston/O=$org/OU=IT/CN=$org.com" \
        -addext "subjectAltName = DNS:$org.com,DNS:*.$org.com,DNS:localhost,IP:127.0.0.1" \
        -addext "keyUsage = critical, digitalSignature, keyEncipherment, keyAgreement" \
        -addext "extendedKeyUsage = serverAuth,clientAuth" \
        -addext "basicConstraints = CA:FALSE" \
        -addext "subjectKeyIdentifier = hash" \
        -keyout "$org.key" -out "$org.csr"

    sign_csr "$org" "$ca_org"
}

create_root_ca_creds "root-ca"

create_org_creds "server" "root-ca"
cat server.key server.crt > server.pem

create_org_creds "direct-client" "root-ca"
cat direct-client.key direct-client.crt > direct-client.pem

create_child_ca_creds "subordinate-ca" "root-ca"
create_child_ca_creds "issuing-ca" "subordinate-ca"

create_org_creds "chained-client" "issuing-ca"
cat chained-client.key chained-client.crt issuing-ca.crt subordinate-ca.crt > chained-client.pem
