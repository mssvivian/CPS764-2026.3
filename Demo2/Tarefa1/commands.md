# Demo 2 - Tarefa 1: interface CLI do ONOS

Topologia (`topologia.py`): 4 switches e 7 hosts. O s2 fica no meio e não tem hosts.

```
h1 h2 h3 - s1 --- s2 --- s3 - h4 h5
                  |
                  s4 - h6 h7
```

Pings usados em todos os testes:
- h1 -> h2: mesmo switch (s1)
- h1 -> h4: passa pelo switch do meio (s1 - s2 - s3)

O `onos.sh` executa um comando na CLI do ONOS por ssh.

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

```bash
./onos.sh apps -a -s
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
```

## 1. Sem Reactive Forwarding

```bash
./onos.sh app deactivate org.onosproject.fwd
```

```
Deactivated org.onosproject.fwd
```

```bash
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
```

```
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3089ms

PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3052ms
```

```bash
./onos.sh intents -m
./onos.sh flows -c
```

```
All (0)
	installed: 0 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


deviceId=of:0000000000000003, flowRuleCount=3
deviceId=of:0000000000000004, flowRuleCount=3
deviceId=of:0000000000000001, flowRuleCount=3
deviceId=of:0000000000000002, flowRuleCount=3
```

## 2. Com Reactive Forwarding

```bash
./onos.sh app activate org.onosproject.fwd
```

```
Activated org.onosproject.fwd
```

```bash
# as regras do fwd expiram depois de 10 s sem tráfego
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./onos.sh intents -m
./onos.sh flows -c
```

```
PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=2.92 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.321 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.035 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.042 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3051ms
rtt min/avg/max/mdev = 0.035/0.830/2.924/1.214 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=5.77 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.623 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.063 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.075 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3056ms
rtt min/avg/max/mdev = 0.063/1.631/5.766/2.397 ms
All (0)
	installed: 0 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


deviceId=of:0000000000000003, flowRuleCount=6
deviceId=of:0000000000000004, flowRuleCount=4
deviceId=of:0000000000000001, flowRuleCount=8
deviceId=of:0000000000000002, flowRuleCount=6
```

## 3. Intents definidos pelo usuário, sem Reactive Forwarding

O fwd é desativado no meio do ping, que para de responder:

```bash
(sleep 5; ./onos.sh app deactivate org.onosproject.fwd) & sudo ip netns exec h1 ping -c 12 -W 1 10.0.0.4
```

```
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=0.061 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.042 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.066 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.073 ms
64 bytes from 10.0.0.4: icmp_seq=5 ttl=64 time=0.039 ms
64 bytes from 10.0.0.4: icmp_seq=6 ttl=64 time=0.079 ms
Deactivated org.onosproject.fwd

--- 10.0.0.4 ping statistics ---
12 packets transmitted, 6 received, 50% packet loss, time 11270ms
rtt min/avg/max/mdev = 0.039/0.060/0.079/0.014 ms
```

```bash
# apaga todos os intents
./onos.sh remove-intent -p -s
./onos.sh intents -m
./onos.sh flows -c
```

```
Using "sync" to remove/purge intents - this may take a while...
Check "summary" to see remove/purge progress.
All (0)
	installed: 0 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


deviceId=of:0000000000000003, flowRuleCount=3
deviceId=of:0000000000000004, flowRuleCount=3
deviceId=of:0000000000000001, flowRuleCount=3
deviceId=of:0000000000000002, flowRuleCount=3
```

### 3.1 Host To Host Intent

Um intent por par de hosts, já vale para ida e volta.

```bash
./onos.sh add-host-intent 00:00:00:00:00:01/None 00:00:00:00:00:02/None
./onos.sh add-host-intent 00:00:00:00:00:01/None 00:00:00:00:00:04/None
./onos.sh intents -m
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./onos.sh flows -c
./onos.sh flows -s -n
```

```
Host to Host intent submitted:
HostToHostIntent{id=0x44, key=0x44, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[00:00:00:00:00:01/None, 00:00:00:00:00:02/None], selector=DefaultTrafficSelector{criteria=[]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, constraints=[LinkTypeConstraint{inclusive=false, types=[OPTICAL]}], resourceGroup=null, one=00:00:00:00:00:01/None, two=00:00:00:00:00:02/None}
Host to Host intent submitted:
HostToHostIntent{id=0x49, key=0x49, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[00:00:00:00:00:01/None, 00:00:00:00:00:04/None], selector=DefaultTrafficSelector{criteria=[]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, constraints=[LinkTypeConstraint{inclusive=false, types=[OPTICAL]}], resourceGroup=null, one=00:00:00:00:00:01/None, two=00:00:00:00:00:04/None}
All (2)
	installed: 2 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0

HostToHost (2)
	installed: 2 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=0.246 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.056 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.052 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.040 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3051ms
rtt min/avg/max/mdev = 0.040/0.098/0.246/0.085 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=0.724 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.060 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.054 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.041 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3062ms
rtt min/avg/max/mdev = 0.041/0.219/0.724/0.291 ms
deviceId=of:0000000000000003, flowRuleCount=5
deviceId=of:0000000000000004, flowRuleCount=3
deviceId=of:0000000000000001, flowRuleCount=7
deviceId=of:0000000000000002, flowRuleCount=5
deviceId=of:0000000000000001, flowRuleCount=4
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:4, ETH_DST:00:00:00:00:00:01, ETH_SRC:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=294, packets=3, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:00:00:00:00:01, ETH_SRC:00:00:00:00:00:02], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:04, ETH_SRC:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:4]]
    ADDED, bytes=294, packets=3, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:02, ETH_SRC:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:2]]
deviceId=of:0000000000000002, flowRuleCount=2
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:00:00:00:00:01, ETH_SRC:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:04, ETH_SRC:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:2]]
deviceId=of:0000000000000003, flowRuleCount=2
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:01, ETH_SRC:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:3]]
    ADDED, bytes=98, packets=1, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:00:00:00:00:04, ETH_SRC:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:1]]
deviceId=of:0000000000000004, flowRuleCount=0
```

```bash
./onos.sh intents
```

```
Id: 0x44
State: INSTALLED
Key: 0x44
Intent type: HostToHostIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Resources: [00:00:00:00:00:01/None, 00:00:00:00:00:02/None]
Treatment: [NOACTION]
Constraints: [LinkTypeConstraint{inclusive=false, types=[OPTICAL]}]
Source host: 00:00:00:00:00:01/None
Destination host: 00:00:00:00:00:02/None

Id: 0x49
State: INSTALLED
Key: 0x49
Intent type: HostToHostIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Resources: [00:00:00:00:00:01/None, 00:00:00:00:00:04/None]
Treatment: [NOACTION]
Constraints: [LinkTypeConstraint{inclusive=false, types=[OPTICAL]}]
Source host: 00:00:00:00:00:01/None
Destination host: 00:00:00:00:00:04/None
```

```bash
# apaga os intents antes do próximo teste, o ping para de novo
./onos.sh remove-intent -p -s
./onos.sh intents -m
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
```

```
Using "sync" to remove/purge intents - this may take a while...
Check "summary" to see remove/purge progress.
All (0)
	installed: 0 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 0 received, 100% packet loss, time 3078ms
```

### 3.2 Point To Point Intent

Um intent por sentido, de uma porta de switch a outra. O `--ethDst` é necessário porque os dois caminhos do h1 entram pela mesma porta (s1/1): sem ele, as regras ficam iguais e só um dos pings funciona.

```bash
# h1 <-> h2
./onos.sh add-point-intent --ethDst 00:00:00:00:00:02 of:0000000000000001/1 of:0000000000000001/2
./onos.sh add-point-intent --ethDst 00:00:00:00:00:01 of:0000000000000001/2 of:0000000000000001/1
# h1 <-> h4
./onos.sh add-point-intent --ethDst 00:00:00:00:00:04 of:0000000000000001/1 of:0000000000000003/1
./onos.sh add-point-intent --ethDst 00:00:00:00:00:01 of:0000000000000003/1 of:0000000000000001/1
./onos.sh intents -m
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.2
sudo ip netns exec h1 ping -c 4 -W 1 10.0.0.4
./onos.sh flows -c
./onos.sh flows -s -n
```

```
Point to point intent submitted:
PointToPointIntent{id=0x4e, key=0x4e, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[], selector=DefaultTrafficSelector{criteria=[ETH_DST:00:00:00:00:00:02]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, ingress=FilteredConnectPoint{connectPoint=of:0000000000000001/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, egress=FilteredConnectPoint{connectPoint=of:0000000000000001/2, trafficSelector=DefaultTrafficSelector{criteria=[]}}, constraints=[], links=null, resourceGroup=null}
Point to point intent submitted:
PointToPointIntent{id=0x51, key=0x51, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[], selector=DefaultTrafficSelector{criteria=[ETH_DST:00:00:00:00:00:01]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, ingress=FilteredConnectPoint{connectPoint=of:0000000000000001/2, trafficSelector=DefaultTrafficSelector{criteria=[]}}, egress=FilteredConnectPoint{connectPoint=of:0000000000000001/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, constraints=[], links=null, resourceGroup=null}
Point to point intent submitted:
PointToPointIntent{id=0x54, key=0x54, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[], selector=DefaultTrafficSelector{criteria=[ETH_DST:00:00:00:00:00:04]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, ingress=FilteredConnectPoint{connectPoint=of:0000000000000001/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, egress=FilteredConnectPoint{connectPoint=of:0000000000000003/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, constraints=[], links=null, resourceGroup=null}
Point to point intent submitted:
PointToPointIntent{id=0x57, key=0x57, appId=DefaultApplicationId{id=2, name=org.onosproject.cli}, priority=100, resources=[], selector=DefaultTrafficSelector{criteria=[ETH_DST:00:00:00:00:00:01]}, treatment=DefaultTrafficTreatment{immediate=[NOACTION], deferred=[], transition=None, meter=[], cleared=false, StatTrigger=null, metadata=null}, ingress=FilteredConnectPoint{connectPoint=of:0000000000000003/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, egress=FilteredConnectPoint{connectPoint=of:0000000000000001/1, trafficSelector=DefaultTrafficSelector{criteria=[]}}, constraints=[], links=null, resourceGroup=null}
All (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0

PointToPoint (4)
	installed: 4 withdrawn: 0 failed: 0
	compiling: 0 installing: 0 recompiling: 0 withdrawing: 0
	installReq: 0 withdrawReq: 0 unknownState: 0


PING 10.0.0.2 (10.0.0.2) 56(84) bytes of data.
64 bytes from 10.0.0.2: icmp_seq=1 ttl=64 time=0.192 ms
64 bytes from 10.0.0.2: icmp_seq=2 ttl=64 time=0.052 ms
64 bytes from 10.0.0.2: icmp_seq=3 ttl=64 time=0.070 ms
64 bytes from 10.0.0.2: icmp_seq=4 ttl=64 time=0.044 ms

--- 10.0.0.2 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3057ms
rtt min/avg/max/mdev = 0.044/0.089/0.192/0.059 ms
PING 10.0.0.4 (10.0.0.4) 56(84) bytes of data.
64 bytes from 10.0.0.4: icmp_seq=1 ttl=64 time=0.512 ms
64 bytes from 10.0.0.4: icmp_seq=2 ttl=64 time=0.042 ms
64 bytes from 10.0.0.4: icmp_seq=3 ttl=64 time=0.058 ms
64 bytes from 10.0.0.4: icmp_seq=4 ttl=64 time=0.043 ms

--- 10.0.0.4 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3060ms
rtt min/avg/max/mdev = 0.042/0.163/0.512/0.201 ms
deviceId=of:0000000000000003, flowRuleCount=5
deviceId=of:0000000000000004, flowRuleCount=3
deviceId=of:0000000000000001, flowRuleCount=7
deviceId=of:0000000000000002, flowRuleCount=5
deviceId=of:0000000000000001, flowRuleCount=4
    ADDED, bytes=294, packets=3, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=294, packets=3, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:02], treatment=[immediate=[OUTPUT:2]]
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:4, ETH_DST:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:4]]
deviceId=of:0000000000000002, flowRuleCount=2
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:2]]
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:2, ETH_DST:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:1]]
deviceId=of:0000000000000003, flowRuleCount=2
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:3, ETH_DST:00:00:00:00:00:04], treatment=[immediate=[OUTPUT:1]]
    ADDED, bytes=0, packets=0, table=0, priority=100, selector=[IN_PORT:1, ETH_DST:00:00:00:00:00:01], treatment=[immediate=[OUTPUT:3]]
deviceId=of:0000000000000004, flowRuleCount=0
```

```bash
./onos.sh intents
```

```
Id: 0x54
State: INSTALLED
Key: 0x54
Intent type: PointToPointIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Common ingress selector: ETH_DST:00:00:00:00:00:04
Treatment: [NOACTION]
Ingress connect points and individual selectors
 -> Connect Point: of:0000000000000001/1   Selector: Inherited
Egress connect points and individual selectors
 -> Connect Point: of:0000000000000003/1   Selector: Inherited

Id: 0x51
State: INSTALLED
Key: 0x51
Intent type: PointToPointIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Common ingress selector: ETH_DST:00:00:00:00:00:01
Treatment: [NOACTION]
Ingress connect points and individual selectors
 -> Connect Point: of:0000000000000001/2   Selector: Inherited
Egress connect points and individual selectors
 -> Connect Point: of:0000000000000001/1   Selector: Inherited

Id: 0x4e
State: INSTALLED
Key: 0x4e
Intent type: PointToPointIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Common ingress selector: ETH_DST:00:00:00:00:00:02
Treatment: [NOACTION]
Ingress connect points and individual selectors
 -> Connect Point: of:0000000000000001/1   Selector: Inherited
Egress connect points and individual selectors
 -> Connect Point: of:0000000000000001/2   Selector: Inherited

Id: 0x57
State: INSTALLED
Key: 0x57
Intent type: PointToPointIntent
Application Id: org.onosproject.cli
Leader Id: 172.17.0.2
Common ingress selector: ETH_DST:00:00:00:00:00:01
Treatment: [NOACTION]
Ingress connect points and individual selectors
 -> Connect Point: of:0000000000000003/1   Selector: Inherited
Egress connect points and individual selectors
 -> Connect Point: of:0000000000000001/1   Selector: Inherited
```

```bash
./onos.sh remove-intent -p -s
```

```
Using "sync" to remove/purge intents - this may take a while...
Check "summary" to see remove/purge progress.
```

Depois, Ctrl+C no terminal 1.
