#!/usr/bin/env bash
# Máquinas virtuais do cenário: dc1 (máquina 1) e dc2 (máquina 2).
# A máquina 3 é o próprio computador, com o ONOS no Docker.
#
# Uso:
#   ./vms.sh inicia            cria (na primeira vez) e liga as duas máquinas
#   ./vms.sh estado            mostra se cada uma está ligada
#   ./vms.sh dc1 <comando>     executa um comando na dc1 (ou na dc2)
#   ./vms.sh desliga           desliga as duas
#   ./vms.sh apaga             desliga e apaga os discos das duas
#
# Cada máquina tem duas interfaces:
#   ger0  rede de gerência do QEMU: SSH, internet e acesso ao ONOS (10.0.2.2)
#   dc0   rede entre os datacenters (10.10.0.0/24), por onde passam os túneis

set -euo pipefail

DIR="${MIRA_DIR:-$HOME/.local/share/mira}"  # imagem, discos e chave SSH
MEM="${MIRA_MEM:-768}"                      # memória de cada máquina, em MB
URL="https://cloud-images.ubuntu.com/jammy/current"
IMG="jammy-server-cloudimg-amd64.img"
VMS="dc1 dc2"

porta_ssh() { echo "220${1#dc}"; }

ligada() { [ -f "$DIR/$1.pid" ] && kill -0 "$(cat "$DIR/$1.pid")" 2>/dev/null; }

executa() {
    local vm=$1; shift
    # No terminal, mostra em qual máquina o comando roda. Sem o /dev/null, o ssh
    # consumiria os comandos seguintes colados no terminal.
    if [ -t 0 ] && [ $# -gt 0 ]; then
        printf '\033[1;36m[%s]\033[0m %s\n' "$vm" "$*" >&2
        exec < /dev/null
    fi
    ssh -i "$DIR/chave" -p "$(porta_ssh "$vm")" -o LogLevel=ERROR -o ConnectTimeout=5 \
        -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null ubuntu@127.0.0.1 "$@"
}

baixa_imagem() {
    [ -f "$DIR/$IMG" ] && return
    echo "*** Baixando a imagem do Ubuntu 22.04"
    curl -f --progress-bar -o "$DIR/$IMG.parcial" "$URL/$IMG"
    local soma
    soma=$(curl -fsS "$URL/SHA256SUMS" | awk -v i="*$IMG" '$2 == i {print $1}')
    echo "$soma  $DIR/$IMG.parcial" | sha256sum -c --quiet
    mv "$DIR/$IMG.parcial" "$DIR/$IMG"
}

cria() {
    local vm=$1 n=${1#dc}
    [ -f "$DIR/$vm.qcow2" ] && return
    echo "*** Criando $vm"
    cat > "$DIR/$vm.user" <<EOF
#cloud-config
hostname: $vm
manage_etc_hosts: true
ssh_authorized_keys:
  - $(cat "$DIR/chave.pub")
package_update: true
packages: [openvswitch-switch]
EOF
    cat > "$DIR/$vm.net" <<EOF
version: 2
ethernets:
  ger0:
    match: {macaddress: "52:54:00:00:00:0$n"}
    set-name: ger0
    dhcp4: true
  dc0:
    match: {macaddress: "52:54:00:00:01:0$n"}
    set-name: dc0
    addresses: [10.10.0.$n/24]
EOF
    cloud-localds -N "$DIR/$vm.net" "$DIR/$vm.seed" "$DIR/$vm.user"
    # O disco guarda só as diferenças em relação à imagem original.
    qemu-img create -q -f qcow2 -F qcow2 -b "$DIR/$IMG" "$DIR/$vm.qcow2" 10G
}

liga() {
    local vm=$1 n=${1#dc}
    ligada "$vm" && return
    echo "*** Ligando $vm"
    qemu-system-x86_64 -name "$vm" -enable-kvm -cpu host -smp 2 -m "$MEM" \
        -display none -daemonize -pidfile "$DIR/$vm.pid" -serial "file:$DIR/$vm.log" \
        -drive "file=$DIR/$vm.qcow2,if=virtio" \
        -drive "file=$DIR/$vm.seed,if=virtio,format=raw,readonly=on" \
        -netdev "user,id=ger,hostfwd=tcp:127.0.0.1:$(porta_ssh "$vm")-:22" \
        -device "virtio-net-pci,netdev=ger,mac=52:54:00:00:00:0$n" \
        -netdev "socket,id=dc,localaddr=127.0.0.1:1234$n,udp=127.0.0.1:1234$((3 - n))" \
        -device "virtio-net-pci,netdev=dc,mac=52:54:00:00:01:0$n"
}

espera() {
    local vm=$1
    echo "*** Esperando $vm"
    for _ in $(seq 90); do
        executa "$vm" true 2>/dev/null && break
        ligada "$vm" || { echo "ERRO: $vm desligou. Ver $DIR/$vm.log"; exit 1; }
        sleep 2
    done
    executa "$vm" 'cloud-init status --wait > /dev/null; command -v ovs-vsctl > /dev/null' \
        || { echo "ERRO: $vm não terminou a instalação. Ver $DIR/$vm.log"; exit 1; }
}

estado() {
    for vm in $VMS; do
        if ligada "$vm"; then echo "$vm: ligada"; else echo "$vm: desligada"; fi
    done
}

desliga() {
    for vm in $VMS; do
        if ligada "$vm"; then executa "$vm" sudo poweroff 2>/dev/null || true; fi
    done
    for vm in $VMS; do
        for _ in $(seq 30); do ligada "$vm" || break; sleep 1; done
        if ligada "$vm"; then kill "$(cat "$DIR/$vm.pid")"; fi
        rm -f "$DIR/$vm.pid"
    done
    estado
}

case "${1:-}" in
    inicia)
        for c in qemu-system-x86_64 qemu-img cloud-localds; do
            command -v "$c" > /dev/null || { echo "ERRO: falta o $c"; exit 1; }
        done
        mkdir -p "$DIR"
        [ -f "$DIR/chave" ] || ssh-keygen -q -t ed25519 -N "" -C mira -f "$DIR/chave"
        baixa_imagem
        for vm in $VMS; do cria "$vm"; liga "$vm"; done
        for vm in $VMS; do espera "$vm"; done
        estado ;;
    estado) estado ;;
    desliga) desliga ;;
    apaga)
        desliga
        for vm in $VMS; do rm -f "$DIR/$vm".{qcow2,seed,user,net,log}; done ;;
    dc1 | dc2) executa "$@" ;;
    *) sed -n '5,10s/^# \{0,1\}//p' "$0"; exit 1 ;;
esac
