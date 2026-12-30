# Partes usadas pelos outros scripts: falar com a API do Zabbix e entrar como Admin.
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
