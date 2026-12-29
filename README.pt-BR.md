# Cronista de Mobilidade a Pé e de Bicicleta · ARA 6093

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Cronista de Mobilidade a Pé e de Bicicleta logo">

**Diário de pedaladas e caminhadas urbanas.** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Diário de pedaladas e caminhadas urbanas. A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Registre a pedalada na mesma noite: a distância some, mas a garça no canal e o mural novo ficam se você escrever.
- Um diário de trajetos pequenos vence um total anual: três quadras até o mercado, duas vezes por semana, é hábito de cidade nascendo.
- Anote o tempo com honestidade: são os registros de chuva que depois provam que sua rotina sobrevive ao inverno.
- Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; seu diário nunca sai desta máquina.

![Screenshot](assets/print.png)

## Como rodar

Você precisa de [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:60930> — EN por padrão, PT/ES no seletor (preferência salva).

## Exemplo real (demo determinística)

Entradas (veja `exemplo/entrada.json`):

- **Pedaladas e caminhadas a registrar na estação** = `120.0`
- **Já registradas** = `47.0`
- **Registradas por semana** = `4.0`
- **Semanas restantes da estação** = `16.0`

Saídas:

- **Falta registrar**: `73.0`
- **Necessário por semana**: `4.56`
- **Projeção de registradas**: `111.0`
- **Progresso até aqui (%)**: `39.17`

```console
$ ./bin/ara6093 demo
Walking & Cycling Mobility Chronicler
{"agent":"ara6093","name":"Walking & Cycling Mobility Chronicler","inputs":[120.0,47.0,4.0,16.0],"result":[73.0,4.56,111.0,39.17]}
$ ./bin/ara6093 calculate 120.0 47.0 4.0 16.0 1
```

![Número principal por ritmo](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | UI web trilíngue |
| `GET /api/health` | `{"ok":true,"agent":"ara6093","port":60930}` |
| `GET /api/demo` | Demo determinística em JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → JSON de resultado |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib ligado só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e em `POST /api/calculate`, e os specs prendem os três aos mesmos números.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus vizinhos, sua casa e suas notas nunca saem desta máquina; exportar e importar são arquivos JSON locais sob seu controle.

## Limites honestos

Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho e nenhum dado de vizinhos ou da sua casa é enviado a lugar nenhum. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Saúde e emergência são só educativos: em emergência, ligue para os serviços de emergência. Um diário de trajetos pequenos vence um total anual: três quadras até o mercado, duas vezes por semana, é hábito de cidade nascendo.

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo com caso conferido à mão, fator de ritmo, validação, limites educativos nos três idiomas, export/import local, página trilíngue, exemplo de acessibilidade - link de pular, foco visível, aria-live, movimento reduzido, texto alternativo - READMEs linkados, gráfico determinístico), a demo, diff do gráfico e build limpo.

## Licença

MIT © 2026 allyxzs. Part of the ARA family (60xx · Neighborhood, City & Urban Life).
