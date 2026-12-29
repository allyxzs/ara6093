# Cronista de Movilidad a Pie y en Bicicleta · ARA 6093

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Cronista de Movilidad a Pie y en Bicicleta logo">

**Diario de pedaleadas y caminatas urbanas.** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Diario de pedaleadas y caminatas urbanas. La demo es offline y determinística: misma entrada, misma salida, siempre.

- Registra la pedaleada la misma noche: la distancia se olvida, pero la garza en el canal y el mural nuevo quedan si los escribes.
- Un diario de trayectos pequeños vence a un total anual: tres cuadras al mercado, dos veces por semana, es un hábito de ciudad naciendo.
- Anota el clima con honestidad: los registros de lluvia son los que luego prueban que tu rutina sobrevive al invierno.
- Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; tu diario nunca sale de esta máquina.

![Screenshot](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:60930> — EN por defecto, PT/ES en el selector (preferencia guardada).

## Ejemplo real (demo determinística)

Entradas (ver `exemplo/entrada.json`):

- **Pedaleadas y caminatas por registrar esta temporada** = `120.0`
- **Ya registradas** = `47.0`
- **Registradas por semana** = `4.0`
- **Semanas restantes de la temporada** = `16.0`

Salidas:

- **Falta registrar**: `73.0`
- **Necesario por semana**: `4.56`
- **Proyección de registradas**: `111.0`
- **Progreso hasta aquí (%)**: `39.17`

```console
$ ./bin/ara6093 demo
Walking & Cycling Mobility Chronicler
{"agent":"ara6093","name":"Walking & Cycling Mobility Chronicler","inputs":[120.0,47.0,4.0,16.0],"result":[73.0,4.56,111.0,39.17]}
$ ./bin/ara6093 calculate 120.0 47.0 4.0 16.0 1
```

![Cifra principal por ritmo](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | UI web trilingüe |
| `GET /api/health` | `{"ok":true,"agent":"ara6093","port":60930}` |
| `GET /api/demo` | Demo determinística en JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → JSON de resultado |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib ligado solo a `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y los specs fijan los tres a los mismos números.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus vecinos, tu casa y tus notas nunca salen de esta máquina; exportar e importar son archivos JSON locales bajo tu control.

## Límites honestos

Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo y ningún dato de vecinos o de tu casa se envía a ningún lugar. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. Salud y emergencia son solo educativos: en una emergencia, llama a los servicios de emergencia. Un diario de trayectos pequeños vence a un total anual: tres cuadras al mercado, dos veces por semana, es un hábito de ciudad naciendo.

## Pruebas

`make check` ejecuta `crystal tool format --check`, `crystal spec` (matemática del núcleo con caso verificado a mano, factor de ritmo, validación, límites educativos en los tres idiomas, export/import local, página trilingüe, ejemplo de accesibilidad - enlace de salto, foco visible, aria-live, movimiento reducido, texto alternativo - READMEs enlazados, gráfico determinístico), la demo, diff del gráfico y compilación limpia.

## Licencia

MIT © 2026 allyxzs. Part of the ARA family (60xx · Neighborhood, City & Urban Life).
