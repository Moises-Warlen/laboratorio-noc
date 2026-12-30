#!/bin/sh
# Cria no Zabbix o usuário "grafana", que só consegue ler os dados.
# Uso: docker compose exec grafana sh /scripts/criar-usuario-de-leitura.sh
API=http://zabbix-tela:8080/api_jsonrpc.php
TOKEN=

chamar() {
  if [ -n "$TOKEN" ]; then
    curl -s "$API" -H 'Content-Type: application/json-rpc' -H "Authorization: Bearer $TOKEN" \
      -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$1\",\"params\":$2}"
  else
    curl -s "$API" -H 'Content-Type: application/json-rpc' \
      -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$1\",\"params\":$2}"
  fi
}

# Pega da resposta o valor de um campo, como "userid":"3".
campo() { sed -n "s/.*\"$1\":\"\([^\"]*\)\".*/\1/p"; }

parar() { echo "Não deu certo: $1"; exit 1; }

printf 'Senha do Admin do Zabbix (não aparece enquanto você digita): '
stty -echo 2>/dev/null
read -r SENHA
stty echo 2>/dev/null
echo
SENHA=$(printf '%s' "$SENHA" | sed 's/\\/\\\\/g; s/"/\\"/g')

RESPOSTA=$(chamar user.login "{\"username\":\"Admin\",\"password\":\"$SENHA\"}")
TOKEN=$(echo "$RESPOSTA" | campo result)
[ -n "$TOKEN" ] || parar "$RESPOSTA"

GRUPO=$(chamar usergroup.get '{"output":["usrgrpid"],"filter":{"name":"Somente leitura"}}' | campo usrgrpid)
if [ -z "$GRUPO" ]; then
  # 2 = permissão de leitura.
  DIREITOS=
  for ID in $(chamar hostgroup.get '{"output":["groupid"]}' | grep -o '"groupid":"[0-9]*"' | grep -o '[0-9]*'); do
    DIREITOS="$DIREITOS,{\"id\":\"$ID\",\"permission\":2}"
  done
  RESPOSTA=$(chamar usergroup.create "{\"name\":\"Somente leitura\",\"hostgroup_rights\":[${DIREITOS#,}]}")
  GRUPO=$(echo "$RESPOSTA" | sed -n 's/.*"usrgrpids":\["\([0-9]*\)".*/\1/p')
  [ -n "$GRUPO" ] || parar "$RESPOSTA"
fi

USUARIO=$(chamar user.get '{"output":["userid"],"filter":{"username":"grafana"}}' | campo userid)
if [ -z "$USUARIO" ]; then
  # roleid 1 = "User role", o perfil comum, sem administração.
  RESPOSTA=$(chamar user.create "{\"username\":\"grafana\",\"passwd\":\"$SENHA_DE_LEITURA\",\"roleid\":\"1\",\"usrgrps\":[{\"usrgrpid\":\"$GRUPO\"}]}")
else
  RESPOSTA=$(chamar user.update "{\"userid\":\"$USUARIO\",\"passwd\":\"$SENHA_DE_LEITURA\"}")
fi
echo "$RESPOSTA" | grep -q '"userids"' || parar "$RESPOSTA"
chamar user.logout '[]' >/dev/null
echo 'Pronto: o Grafana já pode ler os dados do Zabbix.'
