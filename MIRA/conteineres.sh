#!/usr/bin/env bash
# Cria e liga os contêineres LXC, cada um em uma porta fixa do seu switch.
#
#   contêiner   máquina  switch/porta  IP
#   servidor    dc1      s1/1          10.20.0.10
#   cliente     dc1      s2/1          10.20.0.20
#   servidor2   dc2      s3/4          10.20.0.30
#
# A porta 1 do s3 fica livre para o servidor migrado.
#
# O serviço é uma página HTTP com o nome do contêiner e um contador, que
# aumenta 1 por segundo e existe apenas na memória do processo.
#
# Uso: ./conteineres.sh   (depois do rede.sh; ao repetir, reinicia os contêineres)

set -euo pipefail
cd "$(dirname "$0")"

FUNCOES='
set -e

# O CRIU do Ubuntu 22.04 (3.16) falha ao restaurar os contêineres. O do
# repositório do projeto (4.x) funciona.
instala() {
    command -v lxc-create > /dev/null && command -v criu > /dev/null && return
    echo "  instalando o LXC e o CRIU"
    sudo add-apt-repository -y ppa:criu/ppa > /dev/null 2>&1
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
        --no-install-recommends lxc busybox-static criu > /dev/null 2>&1
}

# conteiner <nome> <switch> <porta> <final do IP> <final do MAC>
conteiner() {
    local dir=/var/lib/lxc/$1 veth=v-$1
    if sudo test -d $dir; then
        sudo lxc-stop -k -n $1 2> /dev/null || true
    else
        sudo lxc-create -n $1 -t busybox > /dev/null
    fi
    sudo ovs-vsctl --if-exists del-port $veth

    # MTU de 1450: o VXLAN acrescenta 50 bytes a cada pacote.
    # Sem console nem tty, que o CRIU não consegue salvar.
    sudo tee $dir/config > /dev/null <<EOF
lxc.include = /usr/share/lxc/config/common.conf
lxc.arch = x86_64
lxc.uts.name = $1
lxc.rootfs.path = dir:$dir/rootfs
lxc.mount.auto = proc:mixed sys:ro
lxc.console.path = none
lxc.tty.max = 0
lxc.net.0.type = veth
lxc.net.0.veth.pair = $veth
lxc.net.0.name = eth0
lxc.net.0.flags = up
lxc.net.0.mtu = 1450
lxc.net.0.hwaddr = 00:16:3e:00:00:$5
lxc.net.0.ipv4.address = 10.20.0.$4/24
EOF

    echo "::sysinit:/etc/init.d/rcS" | sudo tee $dir/rootfs/etc/inittab > /dev/null
    echo "#!/bin/sh" | sudo tee $dir/rootfs/etc/init.d/rcS > /dev/null
    if [ $1 != cliente ]; then servico $dir/rootfs; fi

    sudo lxc-start -n $1
    sudo ip link set $veth up
    sudo ovs-vsctl add-port $2 $veth -- set interface $veth ofport_request=$3
    echo "  $1: $2/$3, 10.20.0.$4"
}

servico() {
    sudo mkdir -p $1/www
    sudo tee $1/bin/contador > /dev/null <<"EOF"
#!/bin/sh
n=0
while true; do
    echo "$(hostname): contador em $n" > /www/novo
    mv /www/novo /www/index.html
    n=$((n + 1))
    sleep 1
done
EOF
    sudo chmod +x $1/bin/contador
    sudo tee -a $1/etc/inittab > /dev/null <<EOF
::respawn:/bin/contador
::respawn:/bin/httpd -f -p 80 -h /www
EOF
}
'

echo "*** dc1"
./vms.sh dc1 bash -s <<E1
$FUNCOES
instala
conteiner servidor s1 1 10 01
conteiner cliente s2 1 20 02
E1

echo "*** dc2"
./vms.sh dc2 bash -s <<E2
$FUNCOES
instala
# Desfaz uma migração anterior.
if sudo test -d /var/lib/lxc/servidor; then
    sudo lxc-destroy -f -n servidor > /dev/null
    sudo ovs-vsctl --if-exists del-port v-servidor
fi
conteiner servidor2 s3 4 30 03
E2
