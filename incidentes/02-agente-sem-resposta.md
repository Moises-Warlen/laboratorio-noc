# Incidente 2: o servidor parou de enviar dados

**Falha provocada de propósito em laboratório**, para testar se o monitoramento avisa.

| | |
|---|---|
| Data | 29/12/2026 |
| Começou às | 23:09:07 |
| Alerta às | 23:12:26 |
| Corrigido às | 23:14:52 |
| Alerta fechado às | 23:15:26 |

Do começo até a correção foram 5 minutos e 45 segundos.

## Antes

Os dados chegavam a cada minuto e não havia nenhum problema aberto.

![Grafana antes da falha](imagens/02-antes-grafana.png)

![Zabbix antes da falha](imagens/02-antes-zabbix.png)

## O que o alerta mostrou

"Linux: Zabbix agent is not available (for 3m)", com gravidade média. A regra espera 3 minutos sem resposta, para não avisar por uma falha rápida.

![Alerta aberto no Zabbix](imagens/02-durante-zabbix.png)

![Grafana durante a falha](imagens/02-durante-grafana.png)

## Impacto

O Zabbix ficou sem os dados de CPU, memória e disco. Se outro problema acontecesse nesse servidor, ninguém seria avisado.

## Investigação

`docker compose ps -a` mostrou que só o agente estava parado:

```
SERVICE           STATUS
agente            Exited (0) 3 minutes ago
banco             Up About an hour (healthy)
grafana           Up 15 minutes
zabbix-servidor   Up About an hour
zabbix-tela       Up 57 minutes (healthy)
```

`docker compose logs agente --tail 20` mostrou a hora em que ele parou. O log usa o horário UTC, 3 horas à frente:

```
2026/12/30 02:09:07.433062 Zabbix Agent 2 stopped. (7.0.33)
```

## Causa

O agente foi parado com `docker compose stop agente`. O código `Exited (0)` confirma que ele foi encerrado normalmente, sem erro no programa.

## Correção

`docker compose start agente`. O alerta fechou sozinho 34 segundos depois.

## O que melhorei

Com o agente parado, os números grandes do painel continuaram verdes, com o último valor recebido. Quem olhasse só para eles acharia que estava tudo bem. Agora, sem dado novo por 3 minutos, eles mostram "Sem dado".
