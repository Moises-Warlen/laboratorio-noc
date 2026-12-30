# Laboratório NOC

Laboratório de monitoramento de rede e servidores com Zabbix, rodando em Docker no meu computador. NOC (centro de operação de rede) é a equipe que acompanha se tudo está funcionando e age quando algo cai.

É um ambiente de estudo, sem equipamentos nem dados de clientes.

## Etapas

- [x] 1. Ligar o Zabbix com PostgreSQL
- [ ] 2. Monitorar um servidor Linux
- [ ] 3. Monitorar um MikroTik e um site
- [ ] 4. Painéis no Grafana e avisos no Telegram
- [ ] 5. Provocar falhas e escrever os relatórios de incidente

## Como ligar

Precisa do Docker com o Compose.

1. Copie `.env.example` com o nome `.env` e troque a senha.
2. Rode `docker compose up -d`.
3. Abra `http://localhost:18081`. O primeiro acesso é `Admin`, senha `zabbix`. Troque a senha ao entrar.

## O que cada parte faz

| Serviço | Função |
|---|---|
| `banco` | PostgreSQL, guarda a configuração e o histórico |
| `zabbix-servidor` | Coleta os dados e decide quando existe um problema |
| `zabbix-tela` | O site onde se vê e configura tudo |

A tela só abre no próprio computador, e o banco não fica exposto na rede.
