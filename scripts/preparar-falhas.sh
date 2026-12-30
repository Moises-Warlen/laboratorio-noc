#!/bin/sh
# Cadastra no Zabbix o "Servidor de teste", com o site e o disco que serão derrubados de propósito.
# Uso: docker compose exec grafana sh /scripts/preparar-falhas.sh
. /scripts/comum.sh

HOST='Servidor de teste'

EXISTE=$(chamar host.get "{\"output\":[\"hostid\"],\"filter\":{\"host\":\"$HOST\"}}" | campo hostid)
[ -z "$EXISTE" ] || { chamar user.logout '[]' >/dev/null; echo "O $HOST já está cadastrado."; exit 0; }

GRUPO=$(chamar hostgroup.get '{"output":["groupid"],"filter":{"name":"Linux servers"}}' | campo groupid)
[ -n "$GRUPO" ] || parar 'não achei o grupo "Linux servers" no Zabbix.'

# type 1 = agente do Zabbix, em 127.0.0.1:10050.
RESPOSTA=$(chamar host.create "{\"host\":\"$HOST\",\"groups\":[{\"groupid\":\"$GRUPO\"}],\"interfaces\":[{\"type\":1,\"main\":1,\"useip\":1,\"ip\":\"127.0.0.1\",\"dns\":\"\",\"port\":\"10050\"}]}")
ID=$(echo "$RESPOSTA" | sed -n 's/.*"hostids":\["\([0-9]*\)".*/\1/p')
[ -n "$ID" ] || parar "$RESPOSTA"
INTERFACE=$(chamar hostinterface.get "{\"output\":[\"interfaceid\"],\"hostids\":\"$ID\"}" | campo interfaceid)

# Se algo falhar no meio, apaga o cadastro incompleto para poder tentar de novo.
conferir() {
  echo "$1" | grep -q '"result"' && return
  chamar host.delete "[\"$ID\"]" >/dev/null
  parar "$1"
}

# Disco: pergunta ao agente, a cada 30 segundos, a porcentagem usada de /teste.
conferir "$(chamar item.create "{\"name\":\"Disco de teste em uso\",\"key_\":\"vfs.fs.size[/teste,pused]\",\"hostid\":\"$ID\",\"interfaceid\":\"$INTERFACE\",\"type\":0,\"value_type\":0,\"units\":\"%\",\"delay\":\"30s\"}")"

# Site: abre a página a cada 30 segundos e espera a resposta 200.
conferir "$(chamar httptest.create "{\"name\":\"Site de teste\",\"hostid\":\"$ID\",\"delay\":\"30s\",\"steps\":[{\"name\":\"Página inicial\",\"url\":\"http://site/\",\"status_codes\":\"200\",\"no\":1,\"timeout\":\"5s\"}]}")"

# Gatilhos: as regras que viram alerta. #2 = as duas últimas verificações, para não avisar por um tropeço.
conferir "$(chamar trigger.create "[
  {\"description\":\"Site de teste fora do ar\",\"expression\":\"min(/$HOST/web.test.fail[Site de teste],#2)>0\",\"priority\":4},
  {\"description\":\"Disco de teste acima de 90%\",\"expression\":\"min(/$HOST/vfs.fs.size[/teste,pused],#2)>90\",\"priority\":4}
]")"

chamar user.logout '[]' >/dev/null
echo 'Pronto: o Zabbix está vigiando o site e o disco de teste.'
