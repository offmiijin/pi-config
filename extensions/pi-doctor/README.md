# pi-doctor

Diagnostica dependências e recursos usados pelas extensões do Pi e sugere comandos de instalação conforme a distribuição Linux detectada. A extensão é intencionalmente independente de pacotes npm externos e usa módulos nativos do Node para continuar carregando mesmo quando as dependências de outras extensões estão incompletas.

## Verificações

O relatório pode incluir:

- Node.js (mínimo `24.0.0`), CLI do npm e pacotes npm de runtime das extensões.
- Binários `bubblewrap`, `ripgrep`, `git`, `gh`, `curl` e `pdftotext`.
- Renderer Playwright opcional do `pi-web-search` e disponibilidade de Docker/socket.
- Artefatos do `pi-sandbox` (`seccomp.bpf` e `landlock-exec`), execução do probe de ABI Landlock e disponibilidade de user namespaces.
- ABI Landlock do kernel e, quando solicitada, resposta do SearXNG local.

Os resultados têm status `ok`, `info`, `warn` ou `error`. Recursos opcionais e modos degradados aparecem como informação/aviso; `error` representa uma pendência crítica. As verificações de arquivos e binários comprovam presença ou disponibilidade básica, não substituem um teste completo de execução do sandbox, OCR, Docker ou renderer.

## Como executar

- `/doctor` gera o relatório completo e inclui um probe de rede local do SearXNG em `localhost:4000`.
- `doctor_check` expõe um diagnóstico sem probe de rede para apoiar troubleshooting do agente.
- Em `session_start`, a extensão executa verificações sem rede e só exibe relatório/notificação quando há status `error`; não gera aviso quando não existem pendências críticas.

O registro de `doctor_check` é tolerante à ausência de `typebox`: tenta importá-lo dinamicamente e usa um schema JSON simples como alternativa. A descoberta de dependências também procura os pacotes nas raízes `node_modules` do agente e das extensões.

## Testes

A suíte unitária usa mocks:

```bash
npm run test:pi-doctor
```

O smoke test executa probes contra o ambiente real, sem probe de rede, e falha apenas quando encontra status `error`:

```bash
npm run doctor:check
```
