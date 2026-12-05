# Configuração do Pi

Repositório de configuração do agente Pi, com extensões locais, skills, temas e dependências usadas durante o desenvolvimento. Os recursos são organizados nas pastas `extensions/`, `skills/` e `themes/`.

## Extensões

| Extensão | O que oferece | Documentação |
|---|---|---|
| [`pi-agent-type`](extensions/pi-agent-type/README.md) | Alterna entre os modos `coder`, `planner` e `writer` com `/agent`. | README da extensão |
| [`pi-doctor`](extensions/pi-doctor/README.md) | Diagnostica dependências npm, binários e recursos do ambiente. | README da extensão |
| [`pi-document`](extensions/pi-document/README.md) | Extrai texto de PDFs e imagens; registra `document_extract`. | README da extensão |
| [`pi-github`](extensions/pi-github/README.md) | Consulta e gerencia issues e pull requests pela CLI `gh`; oferece `/github`. | README da extensão |
| [`pi-hooks`](extensions/pi-hooks/README.md) | Aplica verificações de segurança a comandos `bash`, incluindo proteção contra commits em branches protegidas. | README da extensão |
| [`pi-memory`](extensions/pi-memory/README.md) | Mantém memórias globais e por projeto, com busca e extração em background. | [README](extensions/pi-memory/README.md) · [Configuração](extensions/pi-memory/docs/configuration-and-operations.md) |
| [`pi-panels`](extensions/pi-panels/README.md) | Exibe painéis TUI de alterações Git, uso de tokens e memórias. | README da extensão |
| [`pi-sandbox`](extensions/pi-sandbox/README.md) | Isola operações de ferramentas em Linux com bubblewrap e outras camadas do sistema. | [README](extensions/pi-sandbox/README.md) · [Configuração](extensions/pi-sandbox/docs/configuration.md) |
| [`pi-status-bar`](extensions/pi-status-bar/README.md) | Mostra informações do modelo, sessão, projeto e branch na interface TUI. | README da extensão |
| [`pi-todo`](extensions/pi-todo/README.md) | Mantém uma lista ordenada de tarefas na sessão e mostra seu progresso no TUI. | [README](extensions/pi-todo/README.md) · [Documentação](extensions/pi-todo/docs/README.md) |
| [`pi-web-search`](extensions/pi-web-search/README.md) | Pesquisa a web, coleta páginas e acompanha pesquisas com `web_agent`. | [README](extensions/pi-web-search/README.md) · [Configuração](extensions/pi-web-search/docs/configuration-and-operations.md) |

## Skills

As skills estão em `skills/<nome>/SKILL.md` e fornecem instruções reutilizáveis ao agente:

- [`git-commit`](skills/git-commit/SKILL.md) — fluxo de commits Conventional Commits; só deve ser usado quando o usuário pedir explicitamente para commitar.
- [`github-flow`](skills/github-flow/SKILL.md) — orienta busca, criação e manutenção de issues e pull requests com as ferramentas do `pi-github`.

## Temas

Os arquivos JSON de tema estão em `themes/`:

- [`miyake-catppuccin`](themes/miyake-catppuccin.json)
- [`kanagawa`](themes/kanagawa.json)

[`settings.example.json`](settings.example.json) mostra como selecionar um tema pela chave `theme`; o exemplo atual usa `miyake-catppuccin`.

## Pacotes e dependências

O projeto usa **npm workspaces** (`extensions/*`) e requer **Node.js 24 ou superior**. Os manifests e o lockfile na raiz controlam as dependências; há também manifests específicos nas extensões que precisam de pacotes próprios.

Dependências de runtime específicas declaradas pelas extensões:

| Extensão | Pacotes npm |
|---|---|
| `pi-document` | `tesseract.js`, `typebox`, `wasm-feature-detect` |
| `pi-github` | `typebox` |
| `pi-memory` | `typebox` |
| `pi-web-search` | `cheerio`, `typebox` |

A raiz também declara `@earendil-works/pi-tui` e `@rolldown/binding-linux-x64-gnu`. Consulte [`package.json`](package.json), [`package-lock.json`](package-lock.json) e os `package.json` de cada extensão para as versões e dependências de desenvolvimento.

Com Node.js 24+ e npm disponíveis no `PATH`, instale as dependências a partir da raiz:

```bash
./install.sh
```

O script instala `bubblewrap`, `git` e `ripgrep` quando necessário, executa `npm ci --ignore-scripts` e pergunta antes de instalar opcionais: `curl`, GitHub CLI, Poppler, Docker/Compose e Python com `venv`. Node.js não é instalado pelo script; por exemplo, com mise, use `mise install node@24`. Ele suporta `apt`, `dnf`, `pacman`, `zypper` e `apk`; execute como usuário normal, com `sudo` ou `doas` disponível se faltarem pacotes do sistema. Se executar sem terminal interativo, os opcionais são ignorados. Para instalar apenas as dependências npm manualmente, use `npm ci --ignore-scripts`.

Execute os testes a partir da raiz:

```bash
npm test
```

`npm test` executa as suítes configuradas para as extensões. Há também comandos específicos, como `npm run test:pi-sandbox`, `npm run test:github`, `npm run test:websearch`, `npm run test:memory` e `npm run test:todo`. `npm run typecheck` verifica o `pi-sandbox`; `npm run typecheck:pi-panels` verifica o `pi-panels`. O workflow de CI está em [`.github/workflows/ci.yml`](.github/workflows/ci.yml).

Alguns recursos dependem de programas ou serviços externos, conforme o uso: `bubblewrap` para o sandbox; `gh` autenticado para GitHub; `pdftotext`/`pdftoppm` e dados de idioma para alguns fluxos de PDF/OCR; e Docker, um provedor de busca ou chaves de API para opções do `pi-web-search`. Os READMEs das extensões detalham os requisitos opcionais.

## Configurações

- **Configuração geral do Pi:** `settings.json` é local e ignorado pelo Git. [`settings.example.json`](settings.example.json) é um exemplo mínimo, atualmente com a seleção de tema.
- **Sandbox:** [`extensions/pi-sandbox.json`](extensions/pi-sandbox.json) contém a configuração deste ambiente: sandbox habilitado, rede permitida, padrões de arquivos sensíveis mascarados, SSH via `agent` e workspace Git em modo `in-place`. Para as opções e a configuração por projeto confiável (`.pi/sandbox.json`), veja a [referência do sandbox](extensions/pi-sandbox/docs/configuration.md).
- **Busca web:** chaves e opções persistentes ficam em `~/.config/pi-web-search/config.json`, fora do repositório. Também podem ser definidas variáveis como `TAVILY_API_KEY`, `EXA_API_KEY`, `SERPER_API_KEY`, `SEARXNG_KEY` e `SEARXNG_URL`; veja a [documentação de configuração](extensions/pi-web-search/docs/configuration-and-operations.md).
- **Memória:** o `pi-memory` usa o modelo padrão configurado no Pi ou um override gerenciado por `/memory config`. Seus dados ficam em `memories/` no diretório de agente do Pi (pasta ignorada pelo Git); veja [configuração e operação](extensions/pi-memory/docs/configuration-and-operations.md).
- **GitHub:** o `pi-github` usa a CLI `gh` e sua autenticação (`gh auth login` ou `GH_TOKEN`); não armazene tokens no repositório.
- **MCP e credenciais:** `mcp.json`, `auth.json`, `models-store.json` e `settings.json` são arquivos locais ignorados pelo Git. Eles podem conter configurações pessoais ou credenciais; não os inclua em commits.

O `.gitignore` também exclui sessões do Pi, dependências instaladas, caches e dados persistidos de memória. Para opções específicas de uma extensão, consulte sua documentação na tabela acima.
