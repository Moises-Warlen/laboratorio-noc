# Laboratório NOC

Laboratório de monitoramento de rede e servidores com Zabbix e Grafana, rodando em Docker no meu computador. NOC (centro de operação de rede) é a equipe que acompanha se tudo está funcionando e age quando algo cai.

É um ambiente de estudo, sem equipamentos nem dados de clientes.

## Como fica

O painel do Grafana durante uma falha provocada de propósito: os dados pararam de chegar às 23:09, e o alerta aparece embaixo, à direita. O [relatório do incidente](incidentes/02-agente-sem-resposta.md) conta o que aconteceu.

![Painel do Grafana com um alerta aberto](incidentes/imagens/02-durante-grafana.png)

O mesmo alerta no Zabbix:

![Alerta aberto no Zabbix](incidentes/imagens/02-durante-zabbix.png)

## Etapas

- [x] 1. Ligar o Zabbix com PostgreSQL
- [x] 2. Monitorar um Linux e mostrar os dados no Grafana
- [ ] 3. Provocar falhas e escrever os relatórios de incidente
- [ ] 4. Monitorar um MikroTik
- [ ] 5. Avisos no Telegram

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

5. Cadastre o site e o disco de teste:

   ```
   docker compose exec grafana sh /scripts/preparar-falhas.sh
   ```

6. Abra o Grafana em `http://localhost:13000`. O primeiro acesso é `admin`, senha `admin`. Os painéis estão em Dashboards: Laboratório NOC e Serviços e incidentes.

## O que cada parte faz

| Serviço | Função |
|---|---|
| `banco` | PostgreSQL, guarda a configuração e o histórico |
| `zabbix-servidor` | Coleta os dados e decide quando existe um problema |
| `zabbix-tela` | O site onde se vê e configura o Zabbix |
| `agente` | Lê CPU, memória e disco do Linux onde o Docker roda |
| `grafana` | Mostra os dados em painéis |
| `site` | Página simples, feita para ser derrubada nos testes |

## Incidentes

- [A tela do Zabbix não abriu](incidentes/01-porta-ocupada.md): problema real, com uma porta ocupada
- [O servidor parou de enviar dados](incidentes/02-agente-sem-resposta.md): falha provocada, do alerta até a correção

## Decisões

- **Usuário só de leitura:** o Grafana não usa o Admin do Zabbix. Se a senha dele vazar, ninguém muda nada com ela.
- **Acesso só no próprio computador:** as telas abrem em `127.0.0.1`, e o banco não fica exposto na rede.
- **Disco de teste separado:** tem só 100 MB, então dá para encher sem afetar o resto.
- **Painel em arquivo:** ele fica em `grafana/paineis`, então aparece pronto ao ligar e as mudanças ficam registradas no Git.
