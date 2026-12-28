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
../limpa_onos.sh
sudo -v
```

## 3.1 Opções do script

```bash
python3 tarefa3.py --help
```

## 3.2 Linear com 4 switches e 8 hosts

```bash
# linear: 4 switches em fila, 2 hosts em cada switch
sudo python3 tarefa3.py linear --switches 4 --hosts 8 --teste pingall
```

```bash
../limpa_onos.sh
```

Resultado: 56/56

## 3.3 Tree com profundidade 2 e fanout 3

```bash
# tree: 2 níveis de switches (1+3 = 4), 9 hosts nas folhas
sudo python3 tarefa3.py tree --depth 2 --fanout 3 --teste pingall
```

```bash
../limpa_onos.sh
```

Resultado: 72/72

## 3.4 Especificação inválida

```bash
# depth 0 é recusado antes de criar a rede
python3 tarefa3.py tree --depth 0 --fanout 2
```
