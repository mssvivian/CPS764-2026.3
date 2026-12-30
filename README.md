# CPS764 - Fundamentos e Técnicas para Infraestrutura Definida por Software

Trabalhos da disciplina, período 2026.3 (COS/UFRJ).

| Pasta | Conteúdo |
|---|---|
| [Demo1](Demo1) | Topologias no Mininet pela CLI e pela API Python, com o controlador de referência e o ONOS |
| [Demo2](Demo2) | Reactive Forwarding e intents no ONOS, pela CLI e pela API REST |
| [MIRA](MIRA) | Trabalho MIRA!: serviço em dois datacenters com contêineres, OVS, túneis VXLAN e ONOS, e migração de um contêiner |

O `limpa_onos.sh` limpa o Mininet e o ONOS entre uma topologia e outra e é usado em todos os trabalhos.

## Demo 1

- [Relatório](Demo1/relatorio/relatorio.pdf)
- [Vídeos](https://drive.google.com/drive/folders/1f_56AOkWnpsQtaUFE0B_ca5dBGRx-hnv?usp=sharing)
- Comandos: [Tarefa 1](Demo1/Tarefa1/commands.md), [Tarefa 2](Demo1/Tarefa2/commands.md) e [Tarefa 3](Demo1/Tarefa3/commands.md)

## Demo 2

- [Relatório](Demo2/relatorio/relatorio.pdf)
- [Vídeos](https://drive.google.com/drive/folders/1imkDtcg-maAJ--0tIPpWj9W9m2Kedx8E?usp=drive_link)
- Comandos: [Tarefa 1](Demo2/Tarefa1/commands.md), [Tarefa 2](Demo2/Tarefa2/commands.md) e [Tarefa 3](Demo2/Tarefa3/commands.md)

## MIRA!

- [Relatório](MIRA/relatorio/relatorio.pdf)
- [Vídeo](https://drive.google.com/drive/folders/1wdusHYXN-6SJB4nJEHQNCifWiV9HB04d?usp=sharing)
- [Comandos](MIRA/commands.md)

## Ambiente

Mininet 2.3.0, Open vSwitch e ONOS (contêiner `onosproject/onos`, OpenFlow na porta 6653). O MIRA! usa também QEMU/KVM, LXC e CRIU.
