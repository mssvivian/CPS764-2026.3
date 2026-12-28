#!/usr/bin/env python3
"""Tarefa 2 da Demo 1: topologias criadas pela API Python, controladas pelo ONOS.

    (a) single com 13 hosts
    (b) linear com 10 switches e 10 hosts
    (c) tree com profundidade 4 e fanout 5

Uso (o ONOS precisa estar no ar, com OpenFlow na porta 6653):

    sudo python3 tarefa2.py single
    sudo python3 tarefa2.py linear
    sudo python3 tarefa2.py tree

A rede sobe, é testada e encerrada automaticamente. Na single e na linear o
teste é o ``pingall``. Na tree é um ping entre o primeiro e o último host (h1 e
h625), porque o ``pingall`` completo teria 390.000 pings.
"""

import sys
from pathlib import Path

from mininet.log import setLogLevel

# topologias.py fica na pasta Demo1/, um nível acima deste script.
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from topologias import LinearTopo, SingleTopo, TreeTopo, executar

# Topologias pedidas no enunciado, com seus parâmetros fixos e o teste de cada uma.
TOPOLOGIAS = {
    "single": (lambda: SingleTopo(n_hosts=13), "pingall"),
    "linear": (lambda: LinearTopo(n_switches=10, n_hosts=10), "pingall"),
    "tree": (lambda: TreeTopo(depth=4, fanout=5), "par"),
}


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in TOPOLOGIAS:
        sys.exit(f"uso: sudo python3 {sys.argv[0]} {{{'|'.join(TOPOLOGIAS)}}}")
    setLogLevel("info")
    criar_topologia, teste = TOPOLOGIAS[sys.argv[1]]
    executar(criar_topologia(), teste=teste)


if __name__ == "__main__":
    main()
