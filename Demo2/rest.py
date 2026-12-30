#!/usr/bin/env python3
"""Cliente da API REST do ONOS para a Tarefa 2 da Demo 2.

Mostra cada requisição feita (método, caminho, corpo e status) e um resumo da
resposta.

Uso:
    ./rest.py fwd on|off            ativa ou desativa o Reactive Forwarding
    ./rest.py intents               lista os intents
    ./rest.py flows                 número de regras por switch
    ./rest.py flows --regras        inclui as regras criadas por apps e intents
    ./rest.py host-intent h1 h2     cria um Host To Host Intent
    ./rest.py point-intent h1 h2    cria um Point To Point Intent (só h1 -> h2)
    ./rest.py limpa-intents         apaga todos os intents
"""

import argparse
import base64
import json
import sys
import time
import urllib.error
import urllib.request

URL = "http://localhost:8181"
BASE = "/onos/v1"
AUTH = base64.b64encode(b"onos:rocks").decode()
FWD = "org.onosproject.fwd"
APP_ID = "org.onosproject.cli"  # aplicativo dono dos intents, o mesmo da CLI

# Porta de switch em que cada host está ligado (ver topologia.py).
PORTAS = {
    "h1": (1, 1), "h2": (1, 2), "h3": (1, 3),
    "h4": (3, 1), "h5": (3, 2),
    "h6": (4, 1), "h7": (4, 2),
}


def mac(host):
    return f"00:00:00:00:00:{int(host[1:]):02x}"


def ponto(host):
    switch, porta = PORTAS[host]
    return {"device": f"of:{switch:016x}", "port": str(porta)}


def requisicao(metodo, caminho, corpo=None, mostrar=True):
    """Faz a requisição e devolve o JSON da resposta (None se vier vazia)."""
    dados = json.dumps(corpo).encode() if corpo else None
    req = urllib.request.Request(URL + BASE + caminho, data=dados, method=metodo)
    req.add_header("Authorization", f"Basic {AUTH}")
    req.add_header("Accept", "application/json")
    if dados:
        req.add_header("Content-Type", "application/json")
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            status, texto = resp.status, resp.read()
    except urllib.error.HTTPError as erro:
        sys.exit(f"{metodo} {BASE}{caminho} -> {erro.code}\n{erro.read().decode()}")
    except urllib.error.URLError as erro:
        sys.exit(f"ONOS não respondeu: {erro.reason}")
    if mostrar:
        print(f"{metodo} {BASE}{caminho} -> {status}")
        if corpo:
            print(json.dumps(corpo))
    return json.loads(texto) if texto else None


def fwd(args):
    metodo = "POST" if args.estado == "on" else "DELETE"
    requisicao(metodo, f"/applications/{FWD}/active")
    app = requisicao("GET", f"/applications/{FWD}")
    print(f"{app['name']}: {app['state']}")


def intents(args):
    lista = requisicao("GET", "/intents")["intents"]
    print(f"intents: {len(lista)}")
    for i in sorted(lista, key=lambda i: int(i["id"], 16)):
        detalhe = requisicao("GET", f"/intents/{i['appId']}/{i['key']}", mostrar=False)
        if "one" in detalhe:
            extremos = f"{detalhe['one']} <-> {detalhe['two']}"
        else:
            e, s = detalhe["ingressPoint"], detalhe["egressPoint"]
            extremos = f"{e['device']}/{e['port']} -> {s['device']}/{s['port']}"
        print(f"  {i['id']} {i['type']} {i['state']} {extremos}")


def flows(args):
    regras = requisicao("GET", "/flows")["flows"]
    print(f"regras: {len(regras)}")
    switches = requisicao("GET", "/devices", mostrar=False)["devices"]
    for switch in sorted(d["id"] for d in switches if d["available"]):
        do_switch = [r for r in regras if r["deviceId"] == switch]
        print(f"  {switch}: {len(do_switch)}")
        for r in do_switch if args.regras else []:
            if r["appId"] == "org.onosproject.core":
                continue
            campos = [f"{c['type']}={v}" for c in r["selector"]["criteria"]
                      for k, v in c.items() if k != "type"]
            saida = [f"{i['type']}:{i.get('port', '')}" for i in r["treatment"]["instructions"]]
            print(f"    prioridade {r['priority']}: {', '.join(campos)} => {', '.join(saida)}")


def host_intent(args):
    requisicao("POST", "/intents", {
        "type": "HostToHostIntent",
        "appId": APP_ID,
        "priority": 100,
        "one": f"{mac(args.origem)}/None",
        "two": f"{mac(args.destino)}/None",
    })


def point_intent(args):
    requisicao("POST", "/intents", {
        "type": "PointToPointIntent",
        "appId": APP_ID,
        "priority": 100,
        # Sem o destino no seletor, dois intents que entram pela mesma porta
        # geram regras iguais.
        "selector": {"criteria": [{"type": "ETH_DST", "mac": mac(args.destino)}]},
        "ingressPoint": ponto(args.origem),
        "egressPoint": ponto(args.destino),
    })


def limpa_intents(args):
    for i in requisicao("GET", "/intents")["intents"]:
        requisicao("DELETE", f"/intents/{i['appId']}/{i['key']}")
    # A remoção é assíncrona.
    for _ in range(20):
        restam = len(requisicao("GET", "/intents", mostrar=False)["intents"])
        if restam == 0:
            break
        time.sleep(0.5)
    print(f"intents: {restam}")


def main():
    parser = argparse.ArgumentParser(description="Cliente da API REST do ONOS.")
    sub = parser.add_subparsers(dest="comando", required=True)

    p = sub.add_parser("fwd", help="ativa ou desativa o Reactive Forwarding")
    p.add_argument("estado", choices=["on", "off"])
    p.set_defaults(func=fwd)

    sub.add_parser("intents", help="lista os intents").set_defaults(func=intents)

    p = sub.add_parser("flows", help="número de regras por switch")
    p.add_argument("--regras", action="store_true", help="mostra as regras, menos as do core")
    p.set_defaults(func=flows)

    for nome, func in (("host-intent", host_intent), ("point-intent", point_intent)):
        p = sub.add_parser(nome, help=f"cria um {nome}")
        p.add_argument("origem", choices=PORTAS)
        p.add_argument("destino", choices=PORTAS)
        p.set_defaults(func=func)

    sub.add_parser("limpa-intents", help="apaga todos os intents").set_defaults(func=limpa_intents)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()
