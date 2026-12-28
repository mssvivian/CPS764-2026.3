# Demo 1 - Tarefa 3: automação da criação de topologias

O `tarefa3.py` cria a topologia a partir do tipo e das especificações passadas na linha de comando. Ele usa as mesmas classes da Tarefa 2 (`../topologias.py`).

| Tipo | Especificações |
|---|---|
| `linear` | `--switches` e `--hosts` |
| `tree` | `--depth` e `--fanout` |
| `single` | `--hosts` |

## Preparação

```bash
cd Demo1/Tarefa3
docker start onos
```

```bash
../../limpa_onos.sh
sudo -v
```

## 3.1 Opções do script

```bash
python3 tarefa3.py --help
```

```
usage: tarefa3.py [-h] tipo ...

Cria uma topologia no Mininet controlada pelo ONOS.

positional arguments:
  tipo
    single    um switch com N hosts
    linear    switches em fila
    tree      árvore de switches

options:
  -h, --help  show this help message and exit
```

## 3.2 Linear com 4 switches e 8 hosts

```bash
# linear: 4 switches em fila, 2 hosts em cada switch
sudo python3 tarefa3.py linear --switches 4 --hosts 8 --teste pingall
```

```
*** Creating network
*** Adding controller
*** Adding hosts:
h1 h2 h3 h4 h5 h6 h7 h8
*** Adding switches:
s1 s2 s3 s4
*** Adding links:
(h1, s1) (h2, s2) (h3, s3) (h4, s4) (h5, s1) (h6, s2) (h7, s3) (h8, s4) (s1, s2) (s2, s3) (s3, s4)
*** Configuring hosts
h1 h2 h3 h4 h5 h6 h7 h8
*** Topologia: 4 switches, 8 hosts, 11 enlaces
*** Controlador remoto: 127.0.0.1:6653
*** Starting controller
c0
*** Starting 4 switches
s1 s2 s3 s4 ...
*** Waiting for switches to connect
s1 s2 s3 s4
*** Aguardando 5 s a descoberta dos enlaces
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8
h2 -> h1 h3 h4 h5 h6 h7 h8
h3 -> h1 h2 h4 h5 h6 h7 h8
h4 -> h1 h2 h3 h5 h6 h7 h8
h5 -> h1 h2 h3 h4 h6 h7 h8
h6 -> h1 h2 h3 h4 h5 h7 h8
h7 -> h1 h2 h3 h4 h5 h6 h8
h8 -> h1 h2 h3 h4 h5 h6 h7
*** Results: 0% dropped (56/56 received)
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8
h2 -> h1 h3 h4 h5 h6 h7 h8
h3 -> h1 h2 h4 h5 h6 h7 h8
h4 -> h1 h2 h3 h5 h6 h7 h8
h5 -> h1 h2 h3 h4 h6 h7 h8
h6 -> h1 h2 h3 h4 h5 h7 h8
h7 -> h1 h2 h3 h4 h5 h6 h8
h8 -> h1 h2 h3 h4 h5 h6 h7
*** Results: 0% dropped (56/56 received)
*** Stopping 1 controllers
c0
*** Stopping 11 links
...........
*** Stopping 4 switches
s1 s2 s3 s4
*** Stopping 8 hosts
h1 h2 h3 h4 h5 h6 h7 h8
*** Done
```

```bash
../../limpa_onos.sh
```

## 3.3 Tree com profundidade 2 e fanout 3

```bash
# tree: 2 níveis de switches (1+3 = 4), 9 hosts nas folhas
sudo python3 tarefa3.py tree --depth 2 --fanout 3 --teste pingall
```

```
*** Creating network
*** Adding controller
*** Adding hosts:
h1 h2 h3 h4 h5 h6 h7 h8 h9
*** Adding switches:
s1 s2 s3 s4
*** Adding links:
(s1, s2) (s1, s3) (s1, s4) (s2, h1) (s2, h2) (s2, h3) (s3, h4) (s3, h5) (s3, h6) (s4, h7) (s4, h8) (s4, h9)
*** Configuring hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9
*** Topologia: 4 switches, 9 hosts, 12 enlaces
*** Controlador remoto: 127.0.0.1:6653
*** Starting controller
c0
*** Starting 4 switches
s1 s2 s3 s4 ...
*** Waiting for switches to connect
s1 s2 s3 s4
*** Aguardando 5 s a descoberta dos enlaces
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9
h2 -> h1 h3 h4 h5 h6 h7 h8 h9
h3 -> h1 h2 h4 h5 h6 h7 h8 h9
h4 -> h1 h2 h3 h5 h6 h7 h8 h9
h5 -> h1 h2 h3 h4 h6 h7 h8 h9
h6 -> h1 h2 h3 h4 h5 h7 h8 h9
h7 -> h1 h2 h3 h4 h5 h6 h8 h9
h8 -> h1 h2 h3 h4 h5 h6 h7 h9
h9 -> h1 h2 h3 h4 h5 h6 h7 h8
*** Results: 0% dropped (72/72 received)
*** Ping: testing ping reachability
h1 -> h2 h3 h4 h5 h6 h7 h8 h9
h2 -> h1 h3 h4 h5 h6 h7 h8 h9
h3 -> h1 h2 h4 h5 h6 h7 h8 h9
h4 -> h1 h2 h3 h5 h6 h7 h8 h9
h5 -> h1 h2 h3 h4 h6 h7 h8 h9
h6 -> h1 h2 h3 h4 h5 h7 h8 h9
h7 -> h1 h2 h3 h4 h5 h6 h8 h9
h8 -> h1 h2 h3 h4 h5 h6 h7 h9
h9 -> h1 h2 h3 h4 h5 h6 h7 h8
*** Results: 0% dropped (72/72 received)
*** Stopping 1 controllers
c0
*** Stopping 12 links
............
*** Stopping 4 switches
s1 s2 s3 s4
*** Stopping 9 hosts
h1 h2 h3 h4 h5 h6 h7 h8 h9
*** Done
```

```bash
../../limpa_onos.sh
```

## 3.4 Especificação inválida

```bash
# depth 0 é recusado antes de criar a rede
python3 tarefa3.py tree --depth 0 --fanout 2
```

```
usage: tarefa3.py tree [-h] [--ip IP] [--porta PORTA] [--teste {cli,pingall,par,nenhum}]
                       --depth DEPTH --fanout FANOUT
tarefa3.py tree: error: argument --depth: precisa ser um inteiro >= 1
```
