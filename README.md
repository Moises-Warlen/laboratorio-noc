# Laboratório NOC

Laboratório de monitoramento de rede e servidores com Zabbix e Grafana, rodando em Docker no meu computador. NOC (centro de operação de rede) é a equipe que acompanha se tudo está funcionando e age quando algo cai.

É um ambiente de estudo, sem equipamentos nem dados de clientes.

## Etapas

- [x] 1. Ligar o Zabbix com PostgreSQL
- [x] 2. Monitorar um Linux e mostrar os dados no Grafana
- [ ] 3. Monitorar um MikroTik e um site
- [ ] 4. Avisos no Telegram
- [ ] 5. Provocar falhas e escrever os relatórios de incidente

## Como funciona

```
Linux do Docker --> agente --> Zabbix --> Grafana
                                 |
                                 v
                            PostgreSQL
```

## Como ligar

Precisa do Docker com o Compose.

1. Copie `.env.example` com o nome `.env` e troque as senhas.
2. Rode `docker compose up -d`.
3. Abra o Zabbix em `http://localhost:18081`. O primeiro acesso é `Admin`, senha `zabbix`. Troque a senha ao entrar.
4. Crie o usuário que o Grafana usa para ler os dados:

   ```
   docker compose exec grafana sh /scripts/criar-usuario-de-leitura.sh
   ```

5. Abra o Grafana em `http://localhost:13000`. O primeiro acesso é `admin`, senha `admin`. O painel está em Dashboards, com o nome Laboratório NOC.

## O que cada parte faz

| Serviço | Função |
|---|---|
| `banco` | PostgreSQL, guarda a configuração e o histórico |
| `zabbix-servidor` | Coleta os dados e decide quando existe um problema |
| `zabbix-tela` | O site onde se vê e configura o Zabbix |
| `agente` | Lê CPU, memória e disco do Linux onde o Docker roda |
| `grafana` | Mostra os dados em painéis |

## Decisões

- **Usuário só de leitura:** o Grafana não usa o Admin do Zabbix. Se a senha dele vazar, ninguém muda nada com ela.
- **Acesso só no próprio computador:** as telas abrem em `127.0.0.1`, e o banco não fica exposto na rede.
- **Painel em arquivo:** ele fica em `grafana/paineis`, então aparece pronto ao ligar e as mudanças ficam registradas no Git.
