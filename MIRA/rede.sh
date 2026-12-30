#!/usr/bin/env bash
# Cria os três switches e os túneis VXLAN entre os datacenters.
#
#        dc1 (10.10.0.1)              dc2 (10.10.0.2)
#
#     servidor --- s1 ===== VXLAN 1 ===== s3 --- servidor2
#                   |                     ||
#      cliente --- s2 ===== VXLAN 2 =======
#
# Portas:   s1: 1 servidor, 2 s2, 3 túnel    s2: 1 cliente, 2 s1, 3 túnel
#           s3: 1 servidor migrado, 2 túnel s1, 3 túnel s2, 4 servidor2
#
# Uso: ./rede.sh   (com as duas máquinas ligadas; pode ser repetido)

set -euo pipefail
cd "$(dirname "$0")"

ONOS="tcp:10.0.2.2:6653"  # endereço do computador visto pelas máquinas

# fail-mode=secure: sem o ONOS, o switch não encaminha nada. No modo padrão, os
# três switches passariam a encaminhar sozinhos e o triângulo formaria um laço.
FUNCOES='
switch() {
    sudo ovs-vsctl --if-exists del-br $1 -- add-br $1 \
        -- set bridge $1 protocols=OpenFlow13 fail-mode=secure \
           other-config:datapath-id=000000000000000${1#s}
}
porta() {
    sudo ovs-vsctl add-port $1 $2 -- set interface $2 ofport_request=$3 "${@:4}"
}
controlador() { sudo ovs-vsctl set-controller $1 '"$ONOS"'; }
# Espera o ONOS instalar as 3 regras fixas (ARP, LLDP e BDDP).
espera() {
    for _ in $(seq 60); do
        n=$(sudo ovs-ofctl -O OpenFlow13 dump-flows $1 | grep -c priority=40000 || true)
        if [ "$n" -ge 3 ]; then return; fi
        sleep 1
    done
    echo "ERRO: $1 sem as regras do ONOS"; exit 1
}
set -e
'

echo "*** dc1: s1 e s2"
./vms.sh dc1 bash -s <<E1
$FUNCOES
switch s1
switch s2
porta s1 s1-s2 2 type=patch options:peer=s2-s1
porta s2 s2-s1 2 type=patch options:peer=s1-s2
porta s1 vxlan1 3 type=vxlan options:remote_ip=10.10.0.2 options:key=1
porta s2 vxlan2 3 type=vxlan options:remote_ip=10.10.0.2 options:key=2
controlador s1
controlador s2
espera s1
espera s2
E1

echo "*** dc2: s3"
./vms.sh dc2 bash -s <<E2
$FUNCOES
switch s3
porta s3 vxlan1 2 type=vxlan options:remote_ip=10.10.0.1 options:key=1
porta s3 vxlan2 3 type=vxlan options:remote_ip=10.10.0.1 options:key=2
controlador s3
espera s3
E2

echo "*** Switches e túneis criados"
