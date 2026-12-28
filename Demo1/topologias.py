"""Topologias e utilitários comuns às Tarefas 2 e 3 da Demo 1 (Mininet + ONOS).

Usa a API de alto nível do Mininet: cada topologia é uma subclasse de
``mininet.topo.Topo`` e, dentro do ``build``, chama os métodos de nível médio
``addSwitch``, ``addHost`` e ``addLink``. A rede é criada pela classe
``Mininet``, com os switches conectados a um controlador remoto (ONOS).
"""

from functools import partial
from time import sleep

from mininet.cli import CLI
from mininet.log import info
from mininet.net import Mininet
from mininet.node import OVSSwitch, RemoteController
from mininet.topo import Topo

ONOS_IP = "127.0.0.1"
ONOS_PORTA = 6653


class SingleTopo(Topo):
    """Um único switch (s1) ligado a ``n_hosts`` hosts, em estrela."""

    def build(self, n_hosts=13):
        if n_hosts < 1:
            raise ValueError("a topologia single precisa de pelo menos 1 host")
        switch = self.addSwitch("s1")
        for i in range(1, n_hosts + 1):
            self.addLink(self.addHost(f"h{i}"), switch)


class LinearTopo(Topo):
    """``n_switches`` switches em fila (s1 - s2 - ... - sN) e ``n_hosts`` hosts.

    Os hosts são distribuídos entre os switches em rodízio: h1 em s1, h2 em s2
    e assim por diante. Com o mesmo número de switches e hosts, cada switch
    fica com exatamente um host.
    """

    def build(self, n_switches=10, n_hosts=10):
        if n_switches < 1 or n_hosts < 1:
            raise ValueError("a topologia linear precisa de pelo menos 1 switch e 1 host")
        switches = [self.addSwitch(f"s{i}") for i in range(1, n_switches + 1)]

        # Enlaces entre switches vizinhos.
        for anterior, proximo in zip(switches, switches[1:]):
            self.addLink(anterior, proximo)

        # Hosts distribuídos em rodízio.
        for i in range(n_hosts):
            self.addLink(self.addHost(f"h{i + 1}"), switches[i % n_switches])


class TreeTopo(Topo):
    """Árvore de switches com ``depth`` níveis e ``fanout`` filhos por nó.

    Os hosts ficam só nas folhas. Total: (fanout^depth - 1) / (fanout - 1)
    switches e fanout^depth hosts.
    """

    def build(self, depth=4, fanout=5):
        if depth < 1 or fanout < 1:
            raise ValueError("depth e fanout precisam ser pelo menos 1")
        self._contador_switch = 0
        self._contador_host = 0
        self._criar_nivel(depth, fanout)

    def _criar_nivel(self, nivel, fanout):
        """Cria um nó do nível ``nivel`` e seus filhos. Devolve o nome do nó.

        No nível 0 cria um host. Nos demais, cria um switch e liga a ele
        ``fanout`` subárvores do nível de baixo.
        """
        if nivel == 0:
            self._contador_host += 1
            return self.addHost(f"h{self._contador_host}")

        self._contador_switch += 1
        switch = self.addSwitch(f"s{self._contador_switch}")
        for _ in range(fanout):
            self.addLink(switch, self._criar_nivel(nivel - 1, fanout))
        return switch


def criar_rede(topo, ip=ONOS_IP, porta=ONOS_PORTA):
    """Cria a rede Mininet com a topologia dada, controlada pelo ONOS remoto."""
    return Mininet(
        topo=topo,
        controller=partial(RemoteController, ip=ip, port=porta),
        switch=partial(OVSSwitch, protocols="OpenFlow13"),  # versão recomendada p/ ONOS
        autoSetMacs=True,  # MACs previsíveis (00:00:00:00:00:01...)
        waitConnected=True,  # espera os switches se conectarem ao ONOS
    )


def executar(topo, ip=ONOS_IP, porta=ONOS_PORTA, teste="cli"):
    """Sobe a rede, roda o teste escolhido e derruba a rede no final.

    teste:
        ``cli``     abre a CLI do Mininet (padrão);
        ``pingall`` roda o pingall e encerra;
        ``par``     pinga só o primeiro e o último host (útil em redes grandes);
        ``nenhum``  só sobe e derruba a rede.
    """
    net = criar_rede(topo, ip, porta)

    n_sw, n_h, n_l = len(topo.switches()), len(topo.hosts()), len(topo.links())
    info(f"*** Topologia: {n_sw} switches, {n_h} hosts, {n_l} enlaces\n")
    info(f"*** Controlador remoto: {ip}:{porta}\n")

    try:
        net.start()
        if teste in ("pingall", "par"):
            # Tempo para o ONOS descobrir os enlaces entre os switches.
            espera = max(5, n_sw // 5)
            info(f"*** Aguardando {espera} s a descoberta dos enlaces\n")
            sleep(espera)
        if teste == "pingall":
            # O primeiro pingall pode perder pacotes enquanto o ONOS aprende
            # os hosts; o segundo mostra o resultado de verdade.
            net.pingAll()
            net.pingAll()
        elif teste == "par":
            primeiro, ultimo = net.hosts[0], net.hosts[-1]
            net.ping([primeiro, ultimo])
            net.ping([primeiro, ultimo])
        elif teste == "cli":
            CLI(net)
    finally:
        net.stop()
