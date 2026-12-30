#!/usr/bin/env bash
# Migra o contêiner servidor da dc1 para a dc2, com o estado dos processos.
#
#   1. salva os processos com o CRIU e para o servidor na dc1
#   2. copia o contêiner e o estado para a dc2
#   3. restaura o servidor na dc2 e o liga à porta 1 do s3
#   4. refaz os dois intents do servidor com a nova porta
#
# Os intents precisam ter sido criados com as chaves ida-servidor e
# volta-servidor: um intent enviado com a mesma chave substitui o anterior.
#
# Uso: ./migrar.sh

set -euo pipefail
cd "$(dirname "$0")"

DIR=/var/lib/lxc/servidor
ESTADO=/var/tmp/estado-servidor

if ./vms.sh dc2 sudo test -d $DIR < /dev/null; then
    echo "O servidor já foi migrado. Para voltar ao início: ./conteineres.sh"
    exit 1
fi

inicio=$(date +%s%N)
passo() { echo "*** [$(( ($(date +%s%N) - inicio) / 1000000 )) ms] $1"; }

passo "Salvando o estado na dc1"
./vms.sh dc1 "sudo rm -rf $ESTADO; sudo lxc-checkpoint -n servidor -s -D $ESTADO &&
    sudo ovs-vsctl del-port v-servidor" < /dev/null

passo "Copiando para a dc2"
./vms.sh dc1 "sudo tar -C / --numeric-owner -cf - ${DIR#/} ${ESTADO#/}" < /dev/null |
    ./vms.sh dc2 "sudo rm -rf $ESTADO; sudo tar -C / --numeric-owner -xpf -"

# A saída é descartada porque o contêiner a manteria aberta, prendendo o SSH.
passo "Restaurando na dc2"
./vms.sh dc2 "sudo lxc-checkpoint -n servidor -r -d -D $ESTADO > /dev/null 2>&1 &&
    sudo ip link set v-servidor up &&
    sudo ovs-vsctl add-port s3 v-servidor -- set interface v-servidor ofport_request=1" < /dev/null

passo "Refazendo os intents"
../Demo2/onos.sh add-point-intent --key ida-servidor --ethDst 00:16:3e:00:00:01 \
    of:0000000000000002/1 of:0000000000000003/1 > /dev/null
../Demo2/onos.sh add-point-intent --key volta-servidor --ethDst 00:16:3e:00:00:02 \
    of:0000000000000003/1 of:0000000000000002/1 > /dev/null

passo "Migração concluída"
