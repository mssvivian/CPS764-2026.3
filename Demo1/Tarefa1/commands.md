# Demo 1 - Tarefa 1: topologias pela CLI

## Preparação

```bash
cd Demo1/Tarefa1
docker start onos
```

```bash
../limpa_onos.sh
sudo -v
```

```bash
mn --version
docker ps --filter name=onos
```

## Parte 1: controlador de referência

O controlador de referência roda na porta 6633 porque a 6653 é usada pelo ONOS.

### 1.1 Single com 10 hosts

```bash
# single: 1 switch ligado a 10 hosts
sudo mn --topo single,10 --controller ref,port=6633 --test pingall
```

Resultado: 90/90

### 1.2 Linear com 5 switches e 5 hosts

```bash
# linear: 5 switches em fila, 1 host em cada switch
sudo mn --topo linear,5 --controller ref,port=6633 --test pingall
```

Resultado: 20/20

### 1.3 Tree com profundidade 3 e fanout 2

```bash
# tree: 3 níveis de switches (1+2+4 = 7), 8 hosts nas folhas
sudo mn --topo tree,depth=3,fanout=2 --controller ref,port=6633 --test pingall
```

Resultado: 56/56

## Parte 2: ONOS

Mesmas topologias, com os switches conectados ao ONOS na porta 6653 (OpenFlow 1.3). O `--mac` fixa os MACs dos hosts. O `limpa_onos.sh` remove do ONOS os dados da topologia anterior.

### 2.1 Single com 10 hosts

```bash
# single com ONOS: 1 switch ligado a 10 hosts
sudo mn --topo single,10 --mac --controller remote,ip=127.0.0.1,port=6653 --switch ovs,protocols=OpenFlow13 --test pingall+pingall
```

```bash
../limpa_onos.sh
```

Resultado: 90/90

### 2.2 Linear com 5 switches e 5 hosts

O `testa_ping.txt` espera 5 s, para o ONOS descobrir os enlaces, e roda o `pingall` duas vezes.

```bash
# linear com ONOS: 5 switches em fila, 1 host em cada switch
sudo mn --topo linear,5 --mac --controller remote,ip=127.0.0.1,port=6653 --switch ovs,protocols=OpenFlow13 --wait --test none --post testa_ping.txt
```

```bash
../limpa_onos.sh
```

Resultado: 20/20

### 2.3 Tree com profundidade 3 e fanout 2

```bash
# tree com ONOS: 3 níveis de switches (1+2+4 = 7), 8 hosts nas folhas
sudo mn --topo tree,depth=3,fanout=2 --mac --controller remote,ip=127.0.0.1,port=6653 --switch ovs,protocols=OpenFlow13 --wait --test none --post testa_ping.txt
```

```bash
../limpa_onos.sh
```

Resultado: 56/56
