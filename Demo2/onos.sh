#!/usr/bin/env bash
# Executa um comando na CLI do ONOS por ssh, sem abrir a sessão interativa.
#
# Uso: ./onos.sh intents -s

# O ssh pede a senha a um programa externo (SSH_ASKPASS): este mesmo script.
if [ -z "$ONOS_ASKPASS" ]; then
    export ONOS_ASKPASS=1 SSH_ASKPASS_REQUIRE=force
    SSH_ASKPASS="$(realpath "$0")"
    export SSH_ASKPASS
    exec ssh -p 8101 -o LogLevel=ERROR -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null onos@127.0.0.1 "$*" < /dev/null
fi

echo rocks
