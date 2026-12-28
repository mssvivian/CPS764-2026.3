#!/usr/bin/env python3
"""Tarefa 3 da Demo 1: cria uma topologia a partir do tipo e das especificações.

Exemplos (o ONOS precisa estar no ar):

    sudo python3 tarefa3.py single --hosts 13
    sudo python3 tarefa3.py linear --switches 10 --hosts 10
    sudo python3 tarefa3.py linear --switches 4 --hosts 8 --teste pingall
    sudo python3 tarefa3.py tree --depth 4 --fanout 5 --teste par
    sudo python3 tarefa3.py tree --depth 2 --fanout 3 --ip 192.168.0.10 --porta 6653
"""

import argparse
import sys
from pathlib import Path

from mininet.log import setLogLevel

# topologias.py fica na pasta Demo1/, um nível acima deste script.
sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from topologias import ONOS_IP, ONOS_PORTA, LinearTopo, SingleTopo, TreeTopo, executar


def inteiro_positivo(texto):
    """Conversor do argparse que só aceita inteiros >= 1."""
    valor = int(texto)
    if valor < 1:
        raise argparse.ArgumentTypeError("precisa ser um inteiro >= 1")
    return valor


def ler_argumentos():
    """Define a linha de comando: um subcomando por tipo de topologia."""
    parser = argparse.ArgumentParser(
        description="Cria uma topologia no Mininet controlada pelo ONOS."
    )
    comuns = argparse.ArgumentParser(add_help=False)
    comuns.add_argument("--ip", default=ONOS_IP, help=f"IP do ONOS (padrão {ONOS_IP})")
    comuns.add_argument("--porta", type=int, default=ONOS_PORTA,
                        help=f"porta OpenFlow do ONOS (padrão {ONOS_PORTA})")
    comuns.add_argument("--teste", choices=["cli", "pingall", "par", "nenhum"], default="cli",
                        help="o que fazer com a rede no ar (padrão: abrir a CLI)")

    tipos = parser.add_subparsers(dest="tipo", required=True, metavar="tipo")

    single = tipos.add_parser("single", parents=[comuns], help="um switch com N hosts")
    single.add_argument("--hosts", type=inteiro_positivo, required=True)

    linear = tipos.add_parser("linear", parents=[comuns], help="switches em fila")
    linear.add_argument("--switches", type=inteiro_positivo, required=True)
    linear.add_argument("--hosts", type=inteiro_positivo, required=True,
                        help="total de hosts, distribuídos em rodízio entre os switches")

    tree = tipos.add_parser("tree", parents=[comuns], help="árvore de switches")
    tree.add_argument("--depth", type=inteiro_positivo, required=True)
    tree.add_argument("--fanout", type=inteiro_positivo, required=True)

    return parser.parse_args()


def montar_topologia(args):
    """Instancia a classe de topologia correspondente ao tipo pedido."""
    if args.tipo == "single":
        return SingleTopo(n_hosts=args.hosts)
    if args.tipo == "linear":
        return LinearTopo(n_switches=args.switches, n_hosts=args.hosts)
    return TreeTopo(depth=args.depth, fanout=args.fanout)


def main():
    args = ler_argumentos()
    setLogLevel("info")
    executar(montar_topologia(args), ip=args.ip, porta=args.porta, teste=args.teste)


if __name__ == "__main__":
    main()
