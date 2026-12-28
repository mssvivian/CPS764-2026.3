# Demo 1 - Tarefa 2: topologias pela API Python

As classes das topologias estão em `../topologias.py` e o `tarefa2.py` cria cada uma com os parâmetros do enunciado. Usei a API de alto nível (`Topo` e `Mininet`) com `addSwitch`, `addHost` e `addLink`.

## Preparação

```bash
cd Demo1/Tarefa2
docker start onos
```

```bash
../../limpa_onos.sh
sudo -v
```

## Código

```bash
cat ../topologias.py
cat tarefa2.py
```

## 2.1 Single com 13 hosts

```bash
# single: 1 switch ligado a 13 hosts
sudo python3 tarefa2.py single
```

```
*** Creating network
*** Adding controller
*** Adding hosts:
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
*** Adding switches:
s1
*** Adding links:
(h1, s1) (h2, s1) (h3, s1) (h4, s1) (h5, s1) (h6, s1) (h7, s1) (h8, s1) (h9, s1) (h10, s1) (h11, s1) (h12, s1) (h13, s1)
*** Configuring hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
*** Topologia: 1 switches, 13 hosts, 13 enlaces
*** Controlador remoto: 127.0.0.1:6653
*** Starting controller
c0
*** Starting 1 switches
s1 ...
*** Waiting for switches to connect
s1
*** Aguardando 5 s a descoberta dos enlaces
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h2 -> h1 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h3 -> h1 h2 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h4 -> h1 h2 h3 h5 h6 h7 h8 h9 h10 h11 h12 h13
h5 -> h1 h2 h3 h4 h6 h7 h8 h9 h10 h11 h12 h13
h6 -> h1 h2 h3 h4 h5 h7 h8 h9 h10 h11 h12 h13
h7 -> h1 h2 h3 h4 h5 h6 h8 h9 h10 h11 h12 h13
h8 -> h1 h2 h3 h4 h5 h6 h7 h9 h10 h11 h12 h13
h9 -> h1 h2 h3 h4 h5 h6 h7 h8 h10 h11 h12 h13
h10 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h11 h12 h13
h11 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h12 h13
h12 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h13
h13 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12
*** Results: 0% dropped (156/156 received)
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h2 -> h1 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h3 -> h1 h2 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
h4 -> h1 h2 h3 h5 h6 h7 h8 h9 h10 h11 h12 h13
h5 -> h1 h2 h3 h4 h6 h7 h8 h9 h10 h11 h12 h13
h6 -> h1 h2 h3 h4 h5 h7 h8 h9 h10 h11 h12 h13
h7 -> h1 h2 h3 h4 h5 h6 h8 h9 h10 h11 h12 h13
h8 -> h1 h2 h3 h4 h5 h6 h7 h9 h10 h11 h12 h13
h9 -> h1 h2 h3 h4 h5 h6 h7 h8 h10 h11 h12 h13
h10 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h11 h12 h13
h11 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h12 h13
h12 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h13
h13 -> h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12
*** Results: 0% dropped (156/156 received)
*** Stopping 1 controllers
c0
*** Stopping 13 links
.............
*** Stopping 1 switches
s1
*** Stopping 13 hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10 h11 h12 h13
*** Done
```

```bash
../../limpa_onos.sh
```

## 2.2 Linear com 10 switches e 10 hosts

```bash
# linear: 10 switches em fila, 1 host em cada switch
sudo python3 tarefa2.py linear
```

```
*** Creating network
*** Adding controller
*** Adding hosts:
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10
*** Adding switches:
s1 s2 s3 s4 s5 s6 s7 s8 s9 s10
*** Adding links:
(h1, s1) (h2, s2) (h3, s3) (h4, s4) (h5, s5) (h6, s6) (h7, s7) (h8, s8) (h9, s9) (h10, s10) (s1, s2) (s2, s3) (s3, s4) (s4, s5) (s5, s6) (s6, s7) (s7, s8) (s8, s9) (s9, s10)
*** Configuring hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10
*** Topologia: 10 switches, 10 hosts, 19 enlaces
*** Controlador remoto: 127.0.0.1:6653
*** Starting controller
c0
*** Starting 10 switches
s1 s2 s3 s4 s5 s6 s7 s8 s9 s10 ...
*** Waiting for switches to connect
s1 s2 s3 s4 s5 s6 s7 s8 s9 s10
*** Aguardando 5 s a descoberta dos enlaces
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9 h10
h2 -> h1 h3 h4 h5 h6 h7 h8 h9 h10
h3 -> h1 h2 h4 h5 h6 h7 h8 h9 h10
h4 -> h1 h2 h3 h5 h6 h7 h8 h9 h10
h5 -> h1 h2 h3 h4 h6 h7 h8 h9 h10
h6 -> h1 h2 h3 h4 h5 h7 h8 h9 h10
h7 -> h1 h2 h3 h4 h5 h6 h8 h9 h10
h8 -> h1 h2 h3 h4 h5 h6 h7 h9 h10
h9 -> h1 h2 h3 h4 h5 h6 h7 h8 h10
h10 -> h1 h2 h3 h4 h5 h6 h7 h8 h9
*** Results: 0% dropped (90/90 received)
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9 h10
h2 -> h1 h3 h4 h5 h6 h7 h8 h9 h10
h3 -> h1 h2 h4 h5 h6 h7 h8 h9 h10
h4 -> h1 h2 h3 h5 h6 h7 h8 h9 h10
h5 -> h1 h2 h3 h4 h6 h7 h8 h9 h10
h6 -> h1 h2 h3 h4 h5 h7 h8 h9 h10
h7 -> h1 h2 h3 h4 h5 h6 h8 h9 h10
h8 -> h1 h2 h3 h4 h5 h6 h7 h9 h10
h9 -> h1 h2 h3 h4 h5 h6 h7 h8 h10
h10 -> h1 h2 h3 h4 h5 h6 h7 h8 h9
*** Results: 0% dropped (90/90 received)
*** Stopping 1 controllers
c0
*** Stopping 19 links
...................
*** Stopping 10 switches
s1 s2 s3 s4 s5 s6 s7 s8 s9 s10
*** Stopping 10 hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9 h10
*** Done
```

```bash
../../limpa_onos.sh
```

## 2.3 Tree com profundidade 4 e fanout 5

São 156 switches e 625 hosts. O `pingall` teria 390.000 pings, então o teste é entre o primeiro e o último host (h1 e h625). As listas de hosts, switches e enlaces foram cortadas da saída (`[...]`).

```bash
# tree: 4 níveis de switches (1+5+25+125 = 156), 625 hosts nas folhas
sudo python3 tarefa2.py tree
```

```
[...]
*** Topologia: 156 switches, 625 hosts, 780 enlaces
*** Controlador remoto: 127.0.0.1:6653
*** Starting controller
c0
*** Starting 156 switches
[...]
*** Waiting for switches to connect
[...]
*** Aguardando 31 s a descoberta dos enlaces
h1 -> h625
h625 -> h1
*** Results: 0% dropped (2/2 received)
h1 -> h625
h625 -> h1
*** Results: 0% dropped (2/2 received)
*** Stopping 1 controllers
c0
*** Stopping 780 links
[...]
*** Done
```

```bash
../../limpa_onos.sh
```
