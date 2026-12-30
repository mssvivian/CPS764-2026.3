# Demo 2 - Tarefa 2: interface REST do ONOS

Mesmos testes da Tarefa 1, com a mesma topologia e os mesmos pings, agora pela API REST. O `rest.py` faz as requisições e mostra o método, o caminho, o corpo e o status de cada uma.

| Ação | Requisição |
|---|---|
| Ativar o fwd | `POST /onos/v1/applications/org.onosproject.fwd/active` |
| Desativar o fwd | `DELETE /onos/v1/applications/org.onosproject.fwd/active` |
| Listar intents | `GET /onos/v1/intents` |
| Criar intent | `POST /onos/v1/intents` |
| Apagar intent | `DELETE /onos/v1/intents/{appId}/{key}` |
| Listar regras | `GET /onos/v1/flows` |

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

## 1. Sem Reactive Forwarding

```bash
./rest.py fwd off
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./rest.py intents
./rest.py flows
```

```
DELETE /onos/v1/applications/org.onosproject.fwd/active -> 204
GET /onos/v1/applications/org.onosproject.fwd -> 200
org.onosproject.fwd: INSTALLED
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3066ms

PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3075ms

GET /onos/v1/intents -> 200
intents: 0
GET /onos/v1/flows -> 200
regras: 12
  of:0000000000000001: 3
  of:0000000000000002: 3
  of:0000000000000003: 3
  of:0000000000000004: 3
```

## 2. Com Reactive Forwarding

```bash
./rest.py fwd on
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./rest.py intents
./rest.py flows
```

```
POST /onos/v1/applications/org.onosproject.fwd/active -> 200
GET /onos/v1/applications/org.onosproject.fwd -> 200
org.onosproject.fwd: ACTIVE
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=1.92 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.877 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.133 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.084 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3054ms
rtt min/avg/max/mdev = 0.084/0.753/1.920/0.743 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=7.70 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=1.44 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.109 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.120 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3053ms
rtt min/avg/max/mdev = 0.109/2.341/7.700/3.140 ms
GET /onos/v1/intents -> 200
intents: 0
GET /onos/v1/flows -> 200
regras: 24
  of:0000000000000001: 8
  of:0000000000000002: 6
  of:0000000000000003: 6
  of:0000000000000004: 4
```

## 3. Intents definidos pelo usuário, sem Reactive Forwarding

O fwd é desativado no meio do ping, que para de responder:

```bash
(sleep 5; ./rest.py fwd off) & sudo ip netns exec h1 ping -c 12 -W 1 10.0.0.4
```

```
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=12.9 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=1.89 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.125 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.056 ms
64 bytes from 10.0.0.4: icmp_seq=5 ttl=64 time=0.121 ms
64 bytes from 10.0.0.4: icmp_seq=6 ttl=64 time=0.055 ms
DELETE /onos/v1/applications/org.onosproject.fwd/active -> 204
GET /onos/v1/applications/org.onosproject.fwd -> 200
org.onosproject.fwd: INSTALLED

--- 10.0.0.4 ping statistics ---
12 packets transmitted, 6 received, 50% packet loss, time 11196ms
rtt min/avg/max/mdev = 0.055/2.530/12.934/4.699 ms
```

```bash
./rest.py limpa-intents
./rest.py flows
```

```
GET /onos/v1/intents -> 200
intents: 0
GET /onos/v1/flows -> 200
regras: 12
  of:0000000000000001: 3
  of:0000000000000002: 3
  of:0000000000000003: 3
  of:0000000000000004: 3
```

### 3.1 Host To Host Intent

```bash
./rest.py host-intent h1 h2
./rest.py host-intent h1 h4
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./rest.py intents
./rest.py flows --regras
```

```
POST /onos/v1/intents -> 201
{"type": "HostToHostIntent", "appId": "org.onosproject.cli", "priority": 100, "one": "00:00:00:00:00:01/None", "two": "00:00:00:00:00:02/None"}
POST /onos/v1/intents -> 201
{"type": "HostToHostIntent", "appId": "org.onosproject.cli", "priority": 100, "one": "00:00:00:00:00:01/None", "two": "00:00:00:00:00:04/None"}
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=0.199 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.111 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.110 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.075 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3079ms
rtt min/avg/max/mdev = 0.075/0.123/0.199/0.045 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=1.71 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.117 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.127 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.089 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3030ms
rtt min/avg/max/mdev = 0.089/0.509/1.705/0.690 ms
GET /onos/v1/intents -> 200
intents: 2
  0x99 HostToHostIntent INSTALLED 00:00:00:00:00:01/None <-> 00:00:00:00:00:02/None
  0x9e HostToHostIntent INSTALLED 00:00:00:00:00:01/None <-> 00:00:00:00:00:04/None
GET /onos/v1/flows -> 200
regras: 20
  of:0000000000000001: 7
    prioridade 100: IN_PORT=4, ETH_DST=00:00:00:00:00:01, ETH_SRC=00:00:00:00:00:04 => OUTPUT:1
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:04, ETH_SRC=00:00:00:00:00:01 => OUTPUT:4
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:02, ETH_SRC=00:00:00:00:00:01 => OUTPUT:2
    prioridade 100: IN_PORT=2, ETH_DST=00:00:00:00:00:01, ETH_SRC=00:00:00:00:00:02 => OUTPUT:1
  of:0000000000000002: 5
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:04, ETH_SRC=00:00:00:00:00:01 => OUTPUT:2
    prioridade 100: IN_PORT=2, ETH_DST=00:00:00:00:00:01, ETH_SRC=00:00:00:00:00:04 => OUTPUT:1
  of:0000000000000003: 5
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:01, ETH_SRC=00:00:00:00:00:04 => OUTPUT:3
    prioridade 100: IN_PORT=3, ETH_DST=00:00:00:00:00:04, ETH_SRC=00:00:00:00:00:01 => OUTPUT:1
  of:0000000000000004: 3
```

```bash
# apaga os intents antes do próximo teste, o ping para de novo
./rest.py limpa-intents
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
```

```
GET /onos/v1/intents -> 200
DELETE /onos/v1/intents/org.onosproject.cli/0x99 -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0x9e -> 204
intents: 0
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3051ms
```

### 3.2 Point To Point Intent

Um intent por sentido, com o MAC de destino no seletor, como na Tarefa 1.

```bash
./rest.py point-intent h1 h2
./rest.py point-intent h2 h1
./rest.py point-intent h1 h4
./rest.py point-intent h4 h1
sleep 1
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./rest.py intents
./rest.py flows --regras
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
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=0.511 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.112 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.100 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.110 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3080ms
rtt min/avg/max/mdev = 0.100/0.208/0.511/0.174 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=1.84 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.121 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.143 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.137 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3034ms
rtt min/avg/max/mdev = 0.121/0.561/1.843/0.740 ms
GET /onos/v1/intents -> 200
intents: 4
  0xa3 PointToPointIntent INSTALLED of:0000000000000001/1 -> of:0000000000000001/2
  0xa6 PointToPointIntent INSTALLED of:0000000000000001/2 -> of:0000000000000001/1
  0xa9 PointToPointIntent INSTALLED of:0000000000000001/1 -> of:0000000000000003/1
  0xac PointToPointIntent INSTALLED of:0000000000000003/1 -> of:0000000000000001/1
GET /onos/v1/flows -> 200
regras: 20
  of:0000000000000001: 7
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:04 => OUTPUT:4
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:02 => OUTPUT:2
    prioridade 100: IN_PORT=2, ETH_DST=00:00:00:00:00:01 => OUTPUT:1
    prioridade 100: IN_PORT=4, ETH_DST=00:00:00:00:00:01 => OUTPUT:1
  of:0000000000000002: 5
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:04 => OUTPUT:2
    prioridade 100: IN_PORT=2, ETH_DST=00:00:00:00:00:01 => OUTPUT:1
  of:0000000000000003: 5
    prioridade 100: IN_PORT=1, ETH_DST=00:00:00:00:00:01 => OUTPUT:3
    prioridade 100: IN_PORT=3, ETH_DST=00:00:00:00:00:04 => OUTPUT:1
  of:0000000000000004: 3
```

```bash
./rest.py limpa-intents
```

```
GET /onos/v1/intents -> 200
DELETE /onos/v1/intents/org.onosproject.cli/0xa6 -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xac -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xa9 -> 204
DELETE /onos/v1/intents/org.onosproject.cli/0xa3 -> 204
intents: 0
```

Depois, Ctrl+C no terminal 1.
