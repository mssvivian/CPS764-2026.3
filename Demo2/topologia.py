"""Topologia da Demo 2 (Mininet + ONOS), usada nas três tarefas.

    h1 h2 h3 - s1 --- s2 --- s3 - h4 h5
                      |
                      s4 - h6 h7

O s2 é o switch do meio e não tem hosts: todo ping entre hosts de switches
diferentes passa por ele.

A rede fica no ar até o Ctrl+C. Os namespaces dos hosts são registrados com o
nome do host, para aparecerem no ``ip netns``, já que o Mininet não dá nome a eles.

Uso: sudo python3 topologia.py
"""

import signal
import subprocess
from functools import partial

from mininet.log import info, setLogLevel
from mininet.net import Mininet
from mininet.node import OVSSwitch, RemoteController
from mininet.topo import Topo

ONOS_IP = "127.0.0.1"
ONOS_PORTA = 6653

HOSTS = {"s1": ["h1", "h2", "h3"], "s3": ["h4", "h5"], "s4": ["h6", "h7"]}


class Demo2Topo(Topo):
    """Quatro switches em estrela, com o s2 no centro, e sete hosts."""

    def build(self):
        for i in range(1, 5):
            self.addSwitch(f"s{i}")
        # Os hosts são ligados primeiro: h1 fica na porta 1 do s1, h2 na 2...
        for switch, hosts in HOSTS.items():
            for host in hosts:
                self.addLink(self.addHost(host), switch)
        for switch in HOSTS:
            self.addLink(switch, "s2")


def remover_namespaces(nomes):
    for nome in nomes:
        subprocess.run(["ip", "netns", "del", nome], stderr=subprocess.DEVNULL)


def main():
    setLogLevel("info")
    net = Mininet(
        topo=Demo2Topo(),
        controller=partial(RemoteController, ip=ONOS_IP, port=ONOS_PORTA),
        switch=partial(OVSSwitch, protocols="OpenFlow13"),
        autoSetMacs=True,  # h1 = 00:00:00:00:00:01, h2 = 00:00:00:00:00:02...
        waitConnected=True,
    )
    nomes = [host.name for host in net.hosts]
    try:
        net.start()
        remover_namespaces(nomes)  # restos de uma execução interrompida
        for host in net.hosts:
            subprocess.run(["ip", "netns", "attach", host.name, str(host.pid)], check=True)
        info("*** Rede no ar (Ctrl+C para encerrar)\n")
        signal.pause()
    except KeyboardInterrupt:
        info("\n")
    finally:
        remover_namespaces(nomes)
        net.stop()


if __name__ == "__main__":
    main()
