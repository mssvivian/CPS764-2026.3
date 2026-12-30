# MIRA!: serviço em dois datacenters e migração

Duas máquinas virtuais (`dc1` e `dc2`) representam os datacenters. O ONOS roda no próprio computador, como a máquina 3 da figura do enunciado.

Tudo a partir da pasta `MIRA`.

## Preparação

```bash
sudo apt install qemu-system-x86 qemu-utils cloud-image-utils
```

```bash
docker start onos
../limpa_onos.sh
../Demo2/onos.sh app deactivate org.onosproject.fwd
```

```
*** Limpando o Mininet
*** Regras antigas no ONOS: 0
*** Removendo intents do ONOS
*** Removendo switches desconectados do ONOS
  removido of:0000000000000003
  removido of:0000000000000001
  removido of:0000000000000002
*** Removendo hosts registrados no ONOS
*** Estado do ONOS:
  devices: 0
  links: 0
  hosts: 0
  intents: 0
Deactivated org.onosproject.fwd
```

## 1. Máquinas virtuais

```bash
./vms.sh inicia
```

```
*** Ligando dc1
*** Ligando dc2
*** Esperando dc1
*** Esperando dc2
dc1: ligada
dc2: ligada
```

```bash
docker ps --filter name=onos --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}'
./vms.sh dc1 hostnamectl
./vms.sh dc2 hostnamectl
```

```
NAMES     IMAGE              STATUS
onos      onosproject/onos   Up 2 days
[dc1] hostnamectl
 Static hostname: dc1
       Icon name: computer-vm
         Chassis: vm
      Machine ID: 0d13ecc8c3394ae89a24e0ded043e3c1
         Boot ID: 8223c465c9334cd293f1a163e43c5c95
  Virtualization: kvm
Operating System: Ubuntu 22.04.5 LTS
          Kernel: Linux 5.15.0-208-generic
    Architecture: x86-64
 Hardware Vendor: QEMU
  Hardware Model: Standard PC _i440FX + PIIX, 1996_
[dc2] hostnamectl
 Static hostname: dc2
       Icon name: computer-vm
         Chassis: vm
      Machine ID: a09a8412c3514ba1b5ed3a355e8dd7b4
         Boot ID: 3eae0392df3b4e0f82c4e820359f45a6
  Virtualization: kvm
Operating System: Ubuntu 22.04.5 LTS
          Kernel: Linux 5.15.0-208-generic
    Architecture: x86-64
 Hardware Vendor: QEMU
  Hardware Model: Standard PC _i440FX + PIIX, 1996_
```

```bash
./vms.sh dc1 ip -br -4 addr
./vms.sh dc2 ip -br -4 addr
./vms.sh dc1 ping -c 4 10.10.0.2
```

```
[dc1] ip -br -4 addr
lo               UNKNOWN        127.0.0.1/8
ger0             UP             10.0.2.15/24 metric 100
dc0              UP             10.10.0.1/24
lxcbr0           DOWN           10.0.3.1/24
[dc2] ip -br -4 addr
lo               UNKNOWN        127.0.0.1/8
ger0             UP             10.0.2.15/24 metric 100
dc0              UP             10.10.0.2/24
lxcbr0           DOWN           10.0.3.1/24
[dc1] ping -c 4 10.10.0.2
PING 10.10.0.2 (10.10.0.2) 56(84) bytes of data.
64 bytes from 10.10.0.2: icmp_seq=1 ttl=64 time=0.388 ms
64 bytes from 10.10.0.2: icmp_seq=2 ttl=64 time=1.16 ms
64 bytes from 10.10.0.2: icmp_seq=3 ttl=64 time=1.20 ms
64 bytes from 10.10.0.2: icmp_seq=4 ttl=64 time=0.448 ms

--- 10.10.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3021ms
rtt min/avg/max/mdev = 0.388/0.799/1.204/0.382 ms
```

## 2. Switches e túneis

```bash
head -14 rede.sh
./rede.sh
```

```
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

*** dc1: s1 e s2
*** dc2: s3
*** Switches e túneis criados
```

```bash
./vms.sh dc1 sudo ovs-vsctl show
./vms.sh dc2 sudo ovs-vsctl show
```

```
[dc1] sudo ovs-vsctl show
6eef6705-8463-4e09-b187-3842b6152a2a
    Bridge s2
        Controller "tcp:10.0.2.2:6653"
            is_connected: true
        fail_mode: secure
        Port s2-s1
            Interface s2-s1
                type: patch
                options: {peer=s1-s2}
        Port vxlan2
            Interface vxlan2
                type: vxlan
                options: {key="2", remote_ip="10.10.0.2"}
        Port s2
            Interface s2
                type: internal
    Bridge s1
        Controller "tcp:10.0.2.2:6653"
            is_connected: true
        fail_mode: secure
        Port s1
            Interface s1
                type: internal
        Port s1-s2
            Interface s1-s2
                type: patch
                options: {peer=s2-s1}
        Port vxlan1
            Interface vxlan1
                type: vxlan
                options: {key="1", remote_ip="10.10.0.2"}
    ovs_version: "2.17.12"
[dc2] sudo ovs-vsctl show
3ecfb166-3803-4f64-b784-7497087f1f9c
    Bridge s3
        Controller "tcp:10.0.2.2:6653"
            is_connected: true
        fail_mode: secure
        Port vxlan2
            Interface vxlan2
                type: vxlan
                options: {key="2", remote_ip="10.10.0.1"}
        Port vxlan1
            Interface vxlan1
                type: vxlan
                options: {key="1", remote_ip="10.10.0.1"}
        Port s3
            Interface s3
                type: internal
    ovs_version: "2.17.12"
```

## 3. Visão do ONOS

```bash
../Demo2/onos.sh apps -a -s
../Demo2/onos.sh devices -s
../Demo2/onos.sh links
```

```
*  13 org.onosproject.tunnel               3.0.0.SNAPSHOT Tunnel Subsystem
*  21 org.onosproject.optical-model        3.0.0.SNAPSHOT Optical Network Model
*  31 org.onosproject.drivers              3.0.0.SNAPSHOT Default Drivers
*  39 org.onosproject.lldpprovider         3.0.0.SNAPSHOT LLDP Link Provider
*  49 org.onosproject.hostprovider         3.0.0.SNAPSHOT Host Location Provider
*  50 org.onosproject.openflow-base        3.0.0.SNAPSHOT OpenFlow Base Provider
*  51 org.onosproject.openflow             3.0.0.SNAPSHOT OpenFlow Provider Suite
*  65 org.onosproject.gui2                 3.0.0.SNAPSHOT ONOS GUI2
*  96 org.onosproject.virtual              3.0.0.SNAPSHOT Virtual Network Subsystem
* 114 org.onosproject.mobility             3.0.0.SNAPSHOT Host Mobility
* 144 org.onosproject.ofagent              3.0.0.SNAPSHOT OpenFlow Agent
* 158 org.onosproject.proxyarp             3.0.0.SNAPSHOT Proxy ARP/NDP
* 160 org.onosproject.roadm                3.0.0.SNAPSHOT Optical Application
id=of:0000000000000001, available=true, role=MASTER, type=SWITCH, driver=ovs
id=of:0000000000000002, available=true, role=MASTER, type=SWITCH, driver=ovs
id=of:0000000000000003, available=true, role=MASTER, type=SWITCH, driver=ovs
src=of:0000000000000001/2, dst=of:0000000000000002/2, type=DIRECT, state=ACTIVE, expected=false
src=of:0000000000000001/3, dst=of:0000000000000003/2, type=DIRECT, state=ACTIVE, expected=false
src=of:0000000000000002/2, dst=of:0000000000000001/2, type=DIRECT, state=ACTIVE, expected=false
src=of:0000000000000002/3, dst=of:0000000000000003/3, type=DIRECT, state=ACTIVE, expected=false
src=of:0000000000000003/2, dst=of:0000000000000001/3, type=DIRECT, state=ACTIVE, expected=false
src=of:0000000000000003/3, dst=of:0000000000000002/3, type=DIRECT, state=ACTIVE, expected=false
```

## 4. Tráfego nos túneis

Os pacotes capturados são os de descoberta de enlaces do ONOS, encapsulados em VXLAN.

```bash
./vms.sh dc1 sudo timeout 10 tcpdump -n -i dc0 -c 6 udp port 4789 | grep VXLAN
```

```
[dc1] sudo timeout 10 tcpdump -n -i dc0 -c 6 udp port 4789
tcpdump: verbose output suppressed, use -v[v]... for full protocol decode
listening on dc0, link-type EN10MB (Ethernet), snapshot length 262144 bytes
6 packets captured
8 packets received by filter
0 packets dropped by kernel
21:44:15.368906 IP 10.10.0.1.49065 > 10.10.0.2.4789: VXLAN, flags [I] (0x08), vni 1
21:44:15.369019 IP 10.10.0.1.33906 > 10.10.0.2.4789: VXLAN, flags [I] (0x08), vni 1
21:44:15.369502 IP 10.10.0.1.49065 > 10.10.0.2.4789: VXLAN, flags [I] (0x08), vni 2
21:44:15.369589 IP 10.10.0.1.33906 > 10.10.0.2.4789: VXLAN, flags [I] (0x08), vni 2
21:44:15.670180 IP 10.10.0.2.58674 > 10.10.0.1.4789: VXLAN, flags [I] (0x08), vni 1
21:44:15.670180 IP 10.10.0.2.37732 > 10.10.0.1.4789: VXLAN, flags [I] (0x08), vni 1
```

## 5. Contêineres

| Contêiner | Máquina | Switch/porta | IP |
|---|---|---|---|
| `servidor` | dc1 | s1/1 | 10.20.0.10 |
| `cliente` | dc1 | s2/1 | 10.20.0.20 |
| `servidor2` | dc2 | s3/4 | 10.20.0.30 |

O serviço é uma página HTTP com o nome do contêiner e um contador, que aumenta 1 por segundo e existe apenas na memória do processo.

```bash
./conteineres.sh
```

```
*** dc1
  servidor: s1/1, 10.20.0.10
  cliente: s2/1, 10.20.0.20
*** dc2
  servidor2: s3/4, 10.20.0.30
```

```bash
./vms.sh dc1 sudo lxc-ls -f
./vms.sh dc2 sudo lxc-ls -f
```

```
[dc1] sudo lxc-ls -f
NAME     STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
cliente  RUNNING 0         -      10.20.0.20 -    false
servidor RUNNING 0         -      10.20.0.10 -    false
[dc2] sudo lxc-ls -f
NAME      STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
servidor2 RUNNING 0         -      10.20.0.30 -    false
```

## 6. Ligação com o OVS

```bash
./vms.sh dc1 "sudo ovs-ofctl -O OpenFlow13 show s1 | grep addr"
./vms.sh dc1 "sudo ovs-ofctl -O OpenFlow13 show s2 | grep addr"
./vms.sh dc2 "sudo ovs-ofctl -O OpenFlow13 show s3 | grep addr"
```

```
[dc1] sudo ovs-ofctl -O OpenFlow13 show s1 | grep addr
 1(v-servidor): addr:fe:61:19:1c:4b:a5
 2(s1-s2): addr:86:f9:66:60:ac:83
 3(vxlan1): addr:1a:3c:97:8e:b1:7a
 LOCAL(s1): addr:ce:4e:3f:21:6d:42
[dc1] sudo ovs-ofctl -O OpenFlow13 show s2 | grep addr
 1(v-cliente): addr:fe:f5:41:09:ff:54
 2(s2-s1): addr:86:fd:97:a5:14:22
 3(vxlan2): addr:5a:b7:9b:49:83:d4
 LOCAL(s2): addr:52:2a:f7:57:39:46
[dc2] sudo ovs-ofctl -O OpenFlow13 show s3 | grep addr
 2(vxlan1): addr:72:c3:de:27:ea:69
 3(vxlan2): addr:3e:ef:62:e7:dd:1d
 4(v-servidor2): addr:fe:f4:e5:b9:62:34
 LOCAL(s3): addr:6a:ae:b1:db:0f:4f
```

## 7. Serviço, de dentro de cada servidor

```bash
./vms.sh dc1 sudo lxc-attach -n servidor -- wget -q -O - http://127.0.0.1
./vms.sh dc2 sudo lxc-attach -n servidor2 -- wget -q -O - http://127.0.0.1
```

```
[dc1] sudo lxc-attach -n servidor -- wget -q -O - http://127.0.0.1
servidor: contador em 34
[dc2] sudo lxc-attach -n servidor2 -- wget -q -O - http://127.0.0.1
servidor2: contador em 34
```

## 8. Cliente, ainda sem intents

Com o `fwd` desativado e nenhum intent, o cliente não alcança os servidores.

```bash
./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.10
./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.30
```

```
[dc1] sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.10
PING 10.20.0.10 (10.20.0.10): 56 data bytes

--- 10.20.0.10 ping statistics ---
4 packets transmitted, 0 packets received, 100% packet loss
[dc1] sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.30
PING 10.20.0.30 (10.20.0.30): 56 data bytes

--- 10.20.0.30 ping statistics ---
4 packets transmitted, 0 packets received, 100% packet loss
```

```bash
../Demo2/onos.sh intents -m
../Demo2/onos.sh hosts -s
```

```
All (0)
	installed: 0 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


id=00:16:3E:00:00:01/None, mac=00:16:3E:00:00:01, locations=[of:0000000000000001/1], vlan=None, ip(s)=[10.20.0.10]
id=00:16:3E:00:00:02/None, mac=00:16:3E:00:00:02, locations=[of:0000000000000002/1], vlan=None, ip(s)=[10.20.0.20]
id=00:16:3E:00:00:03/None, mac=00:16:3E:00:00:03, locations=[of:0000000000000003/4], vlan=None, ip(s)=[10.20.0.30]
```

## 9. Point To Point Intents

```bash
# cliente <-> servidor
../Demo2/onos.sh add-point-intent --key ida-servidor --ethDst 00:16:3e:00:00:01 of:0000000000000002/1 of:0000000000000001/1
../Demo2/onos.sh add-point-intent --key volta-servidor --ethDst 00:16:3e:00:00:02 of:0000000000000001/1 of:0000000000000002/1
# cliente <-> servidor2
../Demo2/onos.sh add-point-intent --key ida-servidor2 --ethDst 00:16:3e:00:00:03 of:0000000000000002/1 of:0000000000000003/4
../Demo2/onos.sh add-point-intent --key volta-servidor2 --ethDst 00:16:3e:00:00:02 of:0000000000000003/4 of:0000000000000002/1
../Demo2/onos.sh intents -m
```

```
Point to point intent submitted:
PointToPointIntent{..., key=ida-servidor, ...}
Point to point intent submitted:
PointToPointIntent{..., key=volta-servidor, ...}
Point to point intent submitted:
PointToPointIntent{..., key=ida-servidor2, ...}
Point to point intent submitted:
PointToPointIntent{..., key=volta-servidor2, ...}
All (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0

PointToPoint (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0
```

## 10. Cliente acessando os dois datacenters

```bash
./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.10
./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.30
```

```
[dc1] sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.10
PING 10.20.0.10 (10.20.0.10): 56 data bytes
64 bytes from 10.20.0.10: seq=0 ttl=64 time=0.416 ms
64 bytes from 10.20.0.10: seq=1 ttl=64 time=0.214 ms
64 bytes from 10.20.0.10: seq=2 ttl=64 time=0.186 ms
64 bytes from 10.20.0.10: seq=3 ttl=64 time=0.175 ms

--- 10.20.0.10 ping statistics ---
4 packets transmitted, 4 packets received, 0% packet loss
round-trip min/avg/max = 0.175/0.247/0.416 ms
[dc1] sudo lxc-attach -n cliente -- ping -c 4 -W 1 10.20.0.30
PING 10.20.0.30 (10.20.0.30): 56 data bytes
64 bytes from 10.20.0.30: seq=0 ttl=64 time=3.864 ms
64 bytes from 10.20.0.30: seq=1 ttl=64 time=0.582 ms
64 bytes from 10.20.0.30: seq=2 ttl=64 time=1.265 ms
64 bytes from 10.20.0.30: seq=3 ttl=64 time=1.342 ms

--- 10.20.0.30 ping statistics ---
4 packets transmitted, 4 packets received, 0% packet loss
round-trip min/avg/max = 0.582/1.763/3.864 ms
```

```bash
./vms.sh dc1 sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
./vms.sh dc1 sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.30
```

```
[dc1] sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
servidor: contador em 106
[dc1] sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.30
servidor2: contador em 105
```

```bash
../Demo2/onos.sh flows -s -n
```

```
deviceId=of:0000000000000001, flowRuleCount=2
    ADDED, bytes=1010, packets=10, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:2]]
    ADDED, bytes=869, packets=10, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:16:3E:00:00:01], treatment=[immediate=[OUTPUT:1]]
deviceId=of:0000000000000002, flowRuleCount=4
    ADDED, bytes=869, packets=10, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:01], treatment=[immediate=[OUTPUT:2]]
    ADDED, bytes=1010, packets=10, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=945, packets=9, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=803, packets=9, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:03], treatment=[immediate=[OUTPUT:3]]
deviceId=of:0000000000000003, flowRuleCount=2
    ADDED, bytes=803, packets=9, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:16:3E:00:00:03], treatment=[immediate=[OUTPUT:4]]
    ADDED, bytes=945, packets=9, table=0, priority=100, selector=[IN_PORT:4, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:3]]
```

## 11. Uso do túnel

Pacotes ICMP capturados na rede entre os datacenters durante um ping para cada servidor. Só o tráfego do `servidor2` passa por ela.

```bash
./vms.sh dc1 "(sleep 1; sudo lxc-attach -n cliente -- ping -c 4 10.20.0.10 > /dev/null) & sudo timeout 6 tcpdump -l -n -i dc0 udp port 4789 2> /dev/null | grep -c ICMP"
./vms.sh dc1 "(sleep 1; sudo lxc-attach -n cliente -- ping -c 4 10.20.0.30 > /dev/null) & sudo timeout 6 tcpdump -l -n -i dc0 udp port 4789 2> /dev/null | grep ICMP"
```

```
[dc1] (sleep 1; sudo lxc-attach -n cliente -- ping -c 4 10.20.0.10 > /dev/null) & sudo timeout 6 tcpdump -l -n -i dc0 udp port 4789 2> /dev/null | grep -c ICMP
0
[dc1] (sleep 1; sudo lxc-attach -n cliente -- ping -c 4 10.20.0.30 > /dev/null) & sudo timeout 6 tcpdump -l -n -i dc0 udp port 4789 2> /dev/null | grep ICMP
IP 10.20.0.20 > 10.20.0.30: ICMP echo request, id 2560, seq 0, length 64
IP 10.20.0.30 > 10.20.0.20: ICMP echo reply, id 2560, seq 0, length 64
IP 10.20.0.20 > 10.20.0.30: ICMP echo request, id 2560, seq 1, length 64
IP 10.20.0.30 > 10.20.0.20: ICMP echo reply, id 2560, seq 1, length 64
IP 10.20.0.20 > 10.20.0.30: ICMP echo request, id 2560, seq 2, length 64
IP 10.20.0.30 > 10.20.0.20: ICMP echo reply, id 2560, seq 2, length 64
IP 10.20.0.20 > 10.20.0.30: ICMP echo request, id 2560, seq 3, length 64
IP 10.20.0.30 > 10.20.0.20: ICMP echo reply, id 2560, seq 3, length 64
```

## 12. Migração do servidor

O contador é consultado antes e depois da migração, e o ping do cliente continua durante todo o processo.

```bash
./vms.sh dc1 sudo lxc-ls -f
./vms.sh dc2 sudo lxc-ls -f
```

```
[dc1] sudo lxc-ls -f
NAME     STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
cliente  RUNNING 0         -      10.20.0.20 -    false
servidor RUNNING 0         -      10.20.0.10 -    false
[dc2] sudo lxc-ls -f
NAME      STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
servidor2 RUNNING 0         -      10.20.0.30 -    false
```

```bash
./vms.sh dc1 sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 20 10.20.0.10 & sleep 3; ./migrar.sh; wait
./vms.sh dc1 sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
```

```
[dc1] sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
servidor: contador em 156
[1] 171152
[dc1] sudo lxc-attach -n cliente -- ping -c 20 10.20.0.10
PING 10.20.0.10 (10.20.0.10): 56 data bytes
64 bytes from 10.20.0.10: seq=0 ttl=64 time=0.055 ms
64 bytes from 10.20.0.10: seq=1 ttl=64 time=0.082 ms
64 bytes from 10.20.0.10: seq=2 ttl=64 time=0.188 ms
64 bytes from 10.20.0.10: seq=3 ttl=64 time=0.270 ms
*** [0 ms] Salvando o estado na dc1
*** [435 ms] Copiando para a dc2
*** [684 ms] Restaurando na dc2
*** [1131 ms] Refazendo os intents
*** [1410 ms] Migração concluída
64 bytes from 10.20.0.10: seq=5 ttl=64 time=7.085 ms
64 bytes from 10.20.0.10: seq=6 ttl=64 time=4.017 ms
64 bytes from 10.20.0.10: seq=7 ttl=64 time=0.549 ms
64 bytes from 10.20.0.10: seq=8 ttl=64 time=1.365 ms
64 bytes from 10.20.0.10: seq=9 ttl=64 time=0.657 ms
64 bytes from 10.20.0.10: seq=10 ttl=64 time=1.560 ms
64 bytes from 10.20.0.10: seq=11 ttl=64 time=1.488 ms
64 bytes from 10.20.0.10: seq=12 ttl=64 time=1.602 ms
64 bytes from 10.20.0.10: seq=13 ttl=64 time=1.437 ms
64 bytes from 10.20.0.10: seq=14 ttl=64 time=1.256 ms
64 bytes from 10.20.0.10: seq=15 ttl=64 time=1.570 ms
64 bytes from 10.20.0.10: seq=16 ttl=64 time=1.694 ms
64 bytes from 10.20.0.10: seq=17 ttl=64 time=1.673 ms
64 bytes from 10.20.0.10: seq=18 ttl=64 time=1.516 ms
64 bytes from 10.20.0.10: seq=19 ttl=64 time=1.503 ms

--- 10.20.0.10 ping statistics ---
20 packets transmitted, 19 packets received, 5% packet loss
round-trip min/avg/max = 0.055/1.556/7.085 ms
[1]+  Concluído              ./vms.sh dc1 sudo lxc-attach -n cliente -- ping -c 20 10.20.0.10
[dc1] sudo lxc-attach -n cliente -- wget -q -O - http://10.20.0.10
servidor: contador em 175
```

```bash
./vms.sh dc1 sudo lxc-ls -f
./vms.sh dc2 sudo lxc-ls -f
../Demo2/onos.sh intents -m
../Demo2/onos.sh flows -s -n
```

```
[dc1] sudo lxc-ls -f
NAME     STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
cliente  RUNNING 0         -      10.20.0.20 -    false
servidor STOPPED 0         -      -          -    false
[dc2] sudo lxc-ls -f
NAME      STATE   AUTOSTART GROUPS IPV4       IPV6 UNPRIVILEGED
servidor  RUNNING 0         -      10.20.0.10 -    false
servidor2 RUNNING 0         -      10.20.0.30 -    false
All (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0

PointToPoint (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


deviceId=of:0000000000000001, flowRuleCount=0
deviceId=of:0000000000000002, flowRuleCount=3
    ADDED, bytes=4109, packets=45, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:01], treatment=[immediate=[OUTPUT:3]]
    ADDED, bytes=3359, packets=33, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=1195, packets=13, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:03], treatment=[immediate=[OUTPUT:3]]
deviceId=of:0000000000000003, flowRuleCount=4
    ADDED, bytes=1881, packets=20, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:16:3E:00:00:01], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=2022, packets=20, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:3]]
    ADDED, bytes=1195, packets=13, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:16:3E:00:00:03], treatment=[immediate=[OUTPUT:4]]
    ADDED, bytes=1337, packets=13, table=0, priority=100, selector=[IN_PORT:4, ETH_DST:00:16:3E:00:00:02], treatment=[immediate=[OUTPUT:3]]
```

## Encerrar

```bash
./vms.sh desliga
```

```
dc1: desligada
dc2: desligada
```
