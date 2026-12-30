#!/usr/bin/env bash
# Limpa o ambiente entre uma topologia e outra.
#
# 1. sudo mn -c: remove do kernel os restos do Mininet (switches OVS,
#    interfaces virtuais, processos).
# 2. Remove do ONOS, pela API REST, os switches que ficaram desconectados
#    (available=false). O ONOS não apaga esses switches sozinho e continua
#    contando todos eles no painel da GUI.
# 3. Remove do ONOS os hosts que ficaram registrados, para que a próxima
#    topologia comece do zero.
# 4. Remove do ONOS os intents, que seriam reinstalados na próxima topologia.
# 5. Liga no ONOS a opção purgeOnDisconnection, que apaga as regras de
#    encaminhamento de um switch quando ele se desconecta. Sem ela, as regras
#    da topologia anterior continuam valendo na próxima (os switches e os MACs
#    têm os mesmos nomes) e o pingall perde pacotes.
#
# Uso: ./limpa_onos.sh   (rode SEM nenhuma rede do Mininet no ar)

ONOS="http://localhost:8181/onos/v1"
AUTH="onos:rocks"

echo "*** Limpando o Mininet"
sudo mn -c > /dev/null 2>&1

if ! curl -sf -m 10 -u "$AUTH" "$ONOS/devices" -o /dev/null; then
    echo "ERRO: o ONOS não respondeu. Rode 'docker start onos' e espere 1 a 2 minutos."
    exit 1
fi

curl -sf -u "$AUTH" -X POST -H "Content-Type: application/json" \
    -d '{"purgeOnDisconnection":"true"}' \
    "$ONOS/configuration/org.onosproject.net.flow.impl.FlowRuleManager" -o /dev/null \
    || echo "AVISO: não consegui ligar o purgeOnDisconnection no ONOS"

# Precisa ser verificado antes de remover os switches: depois, a API não
# mostra mais as regras deles.
regras=$(curl -s -u "$AUTH" "$ONOS/flows" | python3 -c 'import sys, json; print(len(json.load(sys.stdin)["flows"]))')
echo "*** Regras antigas no ONOS: $regras"
if [ "$regras" != "0" ]; then
    echo "AVISO: sobraram regras da topologia anterior. Rode 'docker restart onos' e depois este script."
fi

echo "*** Removendo intents do ONOS"
for intent in $(curl -s -u "$AUTH" "$ONOS/intents" | python3 -c '
import sys, json
for i in json.load(sys.stdin)["intents"]:
    print(i["appId"] + "/" + i["key"])'); do
    curl -s -u "$AUTH" -X DELETE "$ONOS/intents/$intent" -o /dev/null && echo "  removido $intent"
done

echo "*** Removendo switches desconectados do ONOS"
for dev in $(curl -s -u "$AUTH" "$ONOS/devices" | python3 -c '
import sys, json
for d in json.load(sys.stdin)["devices"]:
    if not d["available"]:
        print(d["id"])'); do
    curl -s -u "$AUTH" -X DELETE "$ONOS/devices/$dev" -o /dev/null && echo "  removido $dev"
done

echo "*** Removendo hosts registrados no ONOS"
for host in $(curl -s -u "$AUTH" "$ONOS/hosts" | python3 -c '
import sys, json
for h in json.load(sys.stdin)["hosts"]:
    print(h["mac"] + "/" + h["vlan"])'); do
    curl -s -u "$AUTH" -X DELETE "$ONOS/hosts/$host" -o /dev/null && echo "  removido $host"
done

echo "*** Estado do ONOS:"
for item in devices links hosts intents; do
    n=$(curl -s -u "$AUTH" "$ONOS/$item" | python3 -c "import sys, json; print(len(json.load(sys.stdin)['$item']))")
    echo "  $item: $n"
done
