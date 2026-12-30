# Demo 2 - Tarefa 3: verificação do sistema

Verificação dos switches, das regras e dos namespaces direto no Linux, sem passar pelo ONOS, em cada situação das Tarefas 1 e 2.

## Preparação

```bash
cd Demo2
docker start onos
```

```bash
../limpa_onos.sh
```

terminal 1 (fica no ar até o fim):

```bash
sudo python3 topologia.py
```

```
*** Creating network
*** Adding controller
*** Adding hosts:
h1 h2 h3 h4 h5 h6 h7
*** Adding switches:
s1 s2 s3 s4
*** Adding links:
(h1, s1) (h2, s1) (h3, s1) (h4, s3) (h5, s3) (h6, s4) (h7, s4) (s1, s2) (s3, s2) (s4, s2)
*** Configuring hosts
h1 h2 h3 h4 h5 h6 h7
*** Starting controller
c0
*** Starting 4 switches
s1 s2 s3 s4 ...
*** Waiting for switches to connect
s1 s2 s3 s4
*** Rede no ar (Ctrl+C para encerrar)
```

terminal 2, também na pasta `Demo2`.

## 1. Switches (ovs-vsctl)

```bash
# nomes, quantidade e portas de cada switch
sudo ovs-vsctl list-br
sudo ovs-vsctl list-br | wc -l
for s in s1 s2 s3 s4; do echo "$s:" $(sudo ovs-vsctl list-ports $s); done
```

```
s1
s2
s3
s4
4
s1: s1-eth1 s1-eth2 s1-eth3 s1-eth4
s2: s2-eth1 s2-eth2 s2-eth3
s3: s3-eth1 s3-eth2 s3-eth3
s4: s4-eth1 s4-eth2 s4-eth3
```

```bash
# controlador e versão do OpenFlow
sudo ovs-vsctl show
sudo ovs-vsctl get bridge s1 protocols
```

```
8886b6bb-d9fe-4ff0-ac0c-f4ad31b47973
    Bridge s1
        Controller "tcp:127.0.0.1:6653"
            is_connected: true
        fail_mode: secure
        Port s1-eth4
            Interface s1-eth4
        Port s1-eth3
            Interface s1-eth3
        Port s1-eth1
            Interface s1-eth1
        Port s1
            Interface s1
                type: internal
        Port s1-eth2
            Interface s1-eth2
    Bridge s4
        Controller "tcp:127.0.0.1:6653"
            is_connected: true
        fail_mode: secure
        Port s4
            Interface s4
                type: internal
        Port s4-eth3
            Interface s4-eth3
        Port s4-eth2
            Interface s4-eth2
        Port s4-eth1
            Interface s4-eth1
    Bridge s3
        Controller "tcp:127.0.0.1:6653"
            is_connected: true
        fail_mode: secure
        Port s3-eth2
            Interface s3-eth2
        Port s3-eth1
            Interface s3-eth1
        Port s3-eth3
            Interface s3-eth3
        Port s3
            Interface s3
                type: internal
    Bridge s2
        Controller "tcp:127.0.0.1:6653"
            is_connected: true
        fail_mode: secure
        Port s2-eth1
            Interface s2-eth1
        Port s2-eth2
            Interface s2-eth2
        Port s2
            Interface s2
                type: internal
        Port s2-eth3
            Interface s2-eth3
    ovs_version: "2.17.12"
[OpenFlow13]
```

## 2. Namespaces (ip netns)

O Mininet cria um namespace por host, mas sem nome. O `topologia.py` registra cada um com o nome do host. Os switches ficam no namespace principal.

```bash
ip netns list
ip netns list | wc -l
for h in h1 h2 h3 h4 h5 h6 h7; do echo "$h:" $(sudo ip netns exec $h ip -br -4 addr show $h-eth0); done
```

```
h7 (id: 13)
h6 (id: 12)
h5 (id: 11)
h4 (id: 10)
h3 (id: 9)
h2 (id: 8)
h1 (id: 7)
7
h1: h1-eth0@if2844 UP 10.0.0.1/8
h2: h2-eth0@if2845 UP 10.0.0.2/8
h3: h3-eth0@if2846 UP 10.0.0.3/8
h4: h4-eth0@if2847 UP 10.0.0.4/8
h5: h5-eth0@if2848 UP 10.0.0.5/8
h6: h6-eth0@if2849 UP 10.0.0.6/8
h7: h7-eth0@if2850 UP 10.0.0.7/8
```

## 3. Regras (ovs-ofctl)

### 3.1 Sem Reactive Forwarding

```bash
./onos.sh app deactivate org.onosproject.fwd
sleep 1
for s in s1 s2 s3 s4; do echo "$s:" $(sudo ovs-ofctl -O OpenFlow13 dump-aggregate $s); done
sudo ovs-ofctl -O OpenFlow13 dump-flows s1
```

```
Deactivated org.onosproject.fwd
s1: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=46 byte_count=6394 flow_count=3
s2: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=134 byte_count=18626 flow_count=3
s3: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=44 byte_count=6116 flow_count=3
s4: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=44 byte_count=6116 flow_count=3
 cookie=0x100007a585b6f, duration=65.644s, table=0, n_packets=23, n_bytes=3197, send_flow_rem priority=40000,dl_type=0x8942 actions=CONTROLLER:65535,clear_actions
 cookie=0x100009465555a, duration=65.644s, table=0, n_packets=23, n_bytes=3197, send_flow_rem priority=40000,dl_type=0x88cc actions=CONTROLLER:65535,clear_actions
 cookie=0x10000ea6f4b8e, duration=65.619s, table=0, n_packets=0, n_bytes=0, send_flow_rem priority=40000,arp actions=CONTROLLER:65535,clear_actions
```

### 3.2 Com Reactive Forwarding

```bash
./onos.sh app activate org.onosproject.fwd
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
for s in s1 s2 s3 s4; do echo "$s:" $(sudo ovs-ofctl -O OpenFlow13 dump-aggregate $s); done
sudo ovs-ofctl -O OpenFlow13 dump-flows s1
```

```
Activated org.onosproject.fwd
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=5.37 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.924 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.102 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.107 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3038ms
rtt min/avg/max/mdev = 0.102/1.625/5.370/2.187 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=6.09 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=1.52 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.057 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.130 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3052ms
rtt min/avg/max/mdev = 0.057/1.948/6.085/2.458 ms
s1: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=84 byte_count=10714 flow_count=8
s2: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=200 byte_count=27554 flow_count=6
s3: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=71 byte_count=9526 flow_count=6
s4: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=64 byte_count=8896 flow_count=4
 cookie=0x100007a585b6f, duration=97.607s, table=0, n_packets=33, n_bytes=4587, send_flow_rem priority=40000,dl_type=0x8942 actions=CONTROLLER:65535,clear_actions
 cookie=0x100009465555a, duration=97.607s, table=0, n_packets=33, n_bytes=4587, send_flow_rem priority=40000,dl_type=0x88cc actions=CONTROLLER:65535,clear_actions
 cookie=0x10000ea6f4b8e, duration=97.582s, table=0, n_packets=4, n_bytes=168, send_flow_rem priority=40000,arp actions=CONTROLLER:65535,clear_actions
 cookie=0x10000021b41dc, duration=7.201s, table=0, n_packets=4, n_bytes=392, send_flow_rem priority=5,ip actions=CONTROLLER:65535,clear_actions
 cookie=0x8700003f9f0001, duration=6.174s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=10,in_port="s1-eth1",dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:02 actions=output:"s1-eth2"
 cookie=0x87000043a3c21c, duration=6.173s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=10,in_port="s1-eth2",dl_src=00:00:00:00:00:02,dl_dst=00:00:00:00:00:01 actions=output:"s1-eth1"
 cookie=0x870000f13c0a7d, duration=3.118s, table=0, n_packets=2, n_bytes=196, send_flow_rem priority=10,in_port="s1-eth1",dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:04 actions=output:"s1-eth4"
 cookie=0x8700008b1f04e0, duration=3.114s, table=0, n_packets=2, n_bytes=196, send_flow_rem priority=10,in_port="s1-eth4",dl_src=00:00:00:00:00:04,dl_dst=00:00:00:00:00:01 actions=output:"s1-eth1"
```

### 3.3 Com Host To Host Intent

```bash
./onos.sh app deactivate org.onosproject.fwd
./onos.sh add-host-intent 00:00:00:00:00:01/None 00:00:00:00:00:02/None
./onos.sh add-host-intent 00:00:00:00:00:01/None 00:00:00:00:00:04/None
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
for s in s1 s2 s3 s4; do echo "$s:" $(sudo ovs-ofctl -O OpenFlow13 dump-aggregate $s); done
# regras dos intents (prioridade 100)
for s in s1 s2 s3; do echo "$s:"; sudo ovs-ofctl -O OpenFlow13 dump-flows $s | grep priority=100,; done
```

```
Deactivated org.onosproject.fwd
Host to Host intent submitted:
HostToHostIntent{id=0xaf, key=0xaf, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[00:00:00:00:00:01/None, 00:00:00:00:00:02/None], selector=DefaultTrafficSelector{criteria=[]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, constraints=[LinkTypeConstraint{inclusive=false, types=[OPTICAL]}], resourceGroup=null, one=00:00:00:00:00:01/None, two=00:00:00:00:00:02/None}
Host to Host intent submitted:
HostToHostIntent{id=0xb4, key=0xb4, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[00:00:00:00:00:01/None, 00:00:00:00:00:04/None], selector=DefaultTrafficSelector{criteria=[]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, constraints=[LinkTypeConstraint{inclusive=false, types=[OPTICAL]}], resourceGroup=null, one=00:00:00:00:00:01/None, two=00:00:00:00:00:04/None}
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=1.40 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.170 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.123 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.123 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3045ms
rtt min/avg/max/mdev = 0.123/0.453/1.396/0.544 ms
s1: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=92 byte_count=12154 flow_count=7
s2: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=248 byte_count=34226 flow_count=5
s3: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=88 byte_count=11792 flow_count=5
s4: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=80 byte_count=11120 flow_count=3
s1:
 cookie=0xb10000ffe26e4c, duration=4.287s, table=0, n_packets=0, n_bytes=0, send_flow_rem priority=100,in_port=1,dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:02 actions=output:2
 cookie=0xb100001f2ab4d0, duration=4.287s, table=0, n_packets=0, n_bytes=0, send_flow_rem priority=100,in_port=2,dl_src=00:00:00:00:00:02,dl_dst=00:00:00:00:00:01 actions=output:1
 cookie=0xb100001093ed3f, duration=4.206s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=4,dl_src=00:00:00:00:00:04,dl_dst=00:00:00:00:00:01 actions=output:1
 cookie=0xb10000b1cb8c44, duration=4.206s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:04 actions=output:4
s2:
 cookie=0xb100004ca671bf, duration=4.218s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=2,dl_src=00:00:00:00:00:04,dl_dst=00:00:00:00:00:01 actions=output:1
 cookie=0xb10000f1f9018c, duration=4.218s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:04 actions=output:2
s3:
 cookie=0xb100009142adce, duration=4.241s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=3,dl_src=00:00:00:00:00:01,dl_dst=00:00:00:00:00:04 actions=output:1
 cookie=0xb1000075ebda16, duration=4.241s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_src=00:00:00:00:00:04,dl_dst=00:00:00:00:00:01 actions=output:3
```

```bash
./onos.sh remove-intent -p -s
```

```
Using "sync" to remove/purge intents - this may take a while...
Check "summary" to see remove/purge progress.
```

### 3.4 Com Point To Point Intent

```bash
./rest.py point-intent h1 h2
./rest.py point-intent h2 h1
./rest.py point-intent h1 h4
./rest.py point-intent h4 h1
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
for s in s1 s2 s3 s4; do echo "$s:" $(sudo ovs-ofctl -O OpenFlow13 dump-aggregate $s); done
for s in s1 s2 s3; do echo "$s:"; sudo ovs-ofctl -O OpenFlow13 dump-flows $s | grep priority=100,; done
```

```
POST /onos/v1/intents -> 201
{"type": "PointToPointIntent", "appId": "org.onosproject.cli", "priority": 100, "selector": {"criteria": [{"type": "ETH_DST", "mac": "00:00:00:00:00:02"}]}, "ingressPoint": {"device": "of:0000000000000001", "port": "1"}, "egressPoint": {"device": "of:0000000000000001", "port": "2"}}
POST /onos/v1/intents -> 201
{"type": "PointToPointIntent", "appId": "org.onosproject.cli", "priority": 100, "selector": {"criteria": [{"type": "ETH_DST", "mac": "00:00:00:00:00:01"}]}, "ingressPoint": {"device": "of:0000000000000001", "port": "2"}, "egressPoint": {"device": "of:0000000000000001", "port": "1"}}
POST /onos/v1/intents -> 201
{"type": "PointToPointIntent", "appId": "org.onosproject.cli", "priority": 100, "selector": {"criteria": [{"type": "ETH_DST", "mac": "00:00:00:00:00:04"}]}, "ingressPoint": {"device": "of:0000000000000001", "port": "1"}, "egressPoint": {"device": "of:0000000000000003", "port": "1"}}
POST /onos/v1/intents -> 201
{"type": "PointToPointIntent", "appId": "org.onosproject.cli", "priority": 100, "selector": {"criteria": [{"type": "ETH_DST", "mac": "00:00:00:00:00:01"}]}, "ingressPoint": {"device": "of:0000000000000003", "port": "1"}, "egressPoint": {"device": "of:0000000000000001", "port": "1"}}
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=0.501 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.132 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.124 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.127 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3088ms
rtt min/avg/max/mdev = 0.124/0.221/0.501/0.161 ms
s1: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=129 byte_count=17200 flow_count=7
s2: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=356 byte_count=49238 flow_count=5
s3: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=125 byte_count=16838 flow_count=5
s4: OFPST_AGGREGATE reply (OF1.3) (xid=0x2): packet_count=116 byte_count=16124 flow_count=3
s1:
 cookie=0xb100005caa3f47, duration=4.503s, table=0, n_packets=0, n_bytes=0, send_flow_rem priority=100,in_port=1,dl_dst=00:00:00:00:00:02 actions=output:2
 cookie=0xb1000038f690f9, duration=4.424s, table=0, n_packets=0, n_bytes=0, send_flow_rem priority=100,in_port=2,dl_dst=00:00:00:00:00:01 actions=output:1
 cookie=0xb100009f272129, duration=4.344s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_dst=00:00:00:00:00:04 actions=output:4
 cookie=0xb100005e5fd3fd, duration=4.263s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=4,dl_dst=00:00:00:00:00:01 actions=output:1
s2:
 cookie=0xb1000069ebf29c, duration=4.360s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_dst=00:00:00:00:00:04 actions=output:2
 cookie=0xb1000099e567c7, duration=4.279s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=2,dl_dst=00:00:00:00:00:01 actions=output:1
s3:
 cookie=0xb100000660b9ff, duration=4.375s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=3,dl_dst=00:00:00:00:00:04 actions=output:1
 cookie=0xb10000b403e59d, duration=4.294s, table=0, n_packets=3, n_bytes=294, send_flow_rem priority=100,in_port=1,dl_dst=00:00:00:00:00:01 actions=output:3
```

```bash
./rest.py limpa-intents
```

```
GET /onos/v1/intents -> 200
DELETE /onos/v1/intents/org.onosproject.cli/0xc2 -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xbf -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xb9 -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xbc -> 204
intents: 0
```

Depois, Ctrl+C no terminal 1. Switches e namespaces somem junto com a rede:

```bash
sudo ovs-vsctl list-br | wc -l
ip netns list | wc -l
```

```
0
0
```
