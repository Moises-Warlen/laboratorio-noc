# Incidente 1: a tela do Zabbix não abriu

Este problema foi real, ao montar o laboratório no Windows.

| | |
|---|---|
| Data | 29/12/2026 |

## O que aconteceu

Ao rodar `docker compose up -d`, o banco e o servidor do Zabbix ligaram, mas a tela não:

```
ports are not available: exposing port TCP 127.0.0.1:8081
```

## Impacto

O Zabbix funcionava por dentro, mas ninguém conseguia abrir a tela.

## Investigação

`netstat -ano | findstr ":8081"` mostrou que a porta já estava em uso:

```
TCP    0.0.0.0:8081           0.0.0.0:0              LISTENING       4
```

O último número é o processo que usa a porta. O 4 é o próprio Windows (System).

`netsh interface ipv4 show excludedportrange protocol=tcp` mostrou a 8081 também na lista de portas reservadas.

## Causa

A porta 8081 já estava em uso no Windows. Não descobri qual serviço a usa.

## Correção

Troquei a porta da tela para 18081 no `compose.yaml` e rodei `docker compose up -d` de novo. A tela abriu, sem precisar parar nenhum serviço do Windows.

## Prevenção

Conferir com `netstat` se a porta está livre antes de escolher.
