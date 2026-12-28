# Demo 1 - Tarefa 2: topologias pela API Python

As classes das topologias estão em `../topologias.py` e o `tarefa2.py` cria cada uma com os parâmetros do enunciado. Usei a API de alto nível (`Topo` e `Mininet`) com `addSwitch`, `addHost` e `addLink`.

## Preparação

```bash
cd Demo1/Tarefa2
docker start onos
```

```bash
../limpa_onos.sh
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

```bash
../limpa_onos.sh
```

Resultado: 156/156

## 2.2 Linear com 10 switches e 10 hosts

```bash
# linear: 10 switches em fila, 1 host em cada switch
sudo python3 tarefa2.py linear
```

```bash
../limpa_onos.sh
```

Resultado: 90/90

## 2.3 Tree com profundidade 4 e fanout 5

São 156 switches e 625 hosts. O `pingall` teria 390.000 pings, então o teste é entre o primeiro e o último host (h1 e h625).

```bash
# tree: 4 níveis de switches (1+5+25+125 = 156), 625 hosts nas folhas
sudo python3 tarefa2.py tree
```

```bash
../limpa_onos.sh
```

Resultado: 2/2
