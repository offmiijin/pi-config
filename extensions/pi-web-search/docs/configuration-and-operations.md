# Configuração e operação

## Comando `/web_search`

| Comando | Ação |
|---|---|
| `/web_search` ou `/web_search help` | Exibe o status de provedores e renderer. |
| `/web_search config` | Abre a seleção interativa de provedor quando a UI está disponível. |
| `/web_search config <provider> <key>` | Salva e valida uma chave de provedor. |
| `/web_search config searxng-url <url>` | Salva uma URL personalizada para SearXNG. |
| `/web_search config renderer install` | Instala o renderer local com Python, Playwright e Chromium. |
| `/web_search config renderer status` | Valida o launcher, o protocolo JSONL e a inicialização do Chromium. |
| `/web_search config renderer <auto\|never\|required>` | Define o modo do renderer. |

Provedores reconhecidos para chaves: `serper`, `exa`, `tavily` e `searxng`. A chave é salva antes da validação; ver [Provedores e cascata de busca](search-providers.md).

## Armazenamento de credenciais

A configuração persistente fica em `~/.config/pi-web-search/config.json` (o arquivo é gravado com permissão `0600`). As variáveis de ambiente correspondentes têm precedência sobre os valores do arquivo:

```text
SERPER_API_KEY
EXA_API_KEY
TAVILY_API_KEY
SEARXNG_KEY
SEARXNG_URL
```

As variáveis devem estar no ambiente do processo que inicia o Pi. O arquivo `.env` na extensão é um exemplo de configuração do Docker Compose para SearXNG; ele não é carregado automaticamente pelo processo Node/Pi.

## Renderer

As opções podem ser definidas por variável de ambiente ou no objeto `renderer` do arquivo `config.json` (`mode`, `command`, `timeoutMs`). Variáveis disponíveis:

| Variável | Efeito |
|---|---|
| `PI_WEB_RENDERER` | Modo: `auto`, `never` ou `required`. |
| `PI_WEB_RENDERER_DIR` | Diretório de instalação usado pelo instalador. |
| `PI_WEB_RENDERER_COMMAND` | Launcher usado pelo cliente. |
| `PI_WEB_RENDERER_TIMEOUT_MS` | Timeout em milissegundos; limitado a 60.000 ms. |

O diretório padrão é `${XDG_DATA_HOME:-~/.local/share}/pi-web-search/renderer`. O timeout padrão é 20.000 ms. Consulte [Coleta e renderer](fetch-and-renderer.md) para o comportamento dos modos e pré-requisitos.

## SearXNG local com Docker Compose

A configuração fornecida publica SearXNG em `http://localhost:4000` (porta `4000` do host para `8080` do container) e monta `searxng/settings.yml`, que já habilita o formato JSON.

Na pasta `extensions/pi-web-search`:

```bash
cp .env.example .env
```

Edite `.env` e substitua o valor de exemplo de `SEARXNG_KEY` por um segredo aleatório. Depois inicie o serviço:

```bash
docker compose up -d
```

Acompanhe o container com `docker compose ps` e pare-o com `docker compose down`. A extensão tenta SearXNG primeiro; por padrão usa `http://localhost:4000`. Para outra URL, use `/web_search config searxng-url <url>` ou `SEARXNG_URL` no ambiente do Pi.

Docker é opcional: pode-se usar qualquer provedor cloud configurado sem instalar SearXNG. O segredo do Compose configura o serviço local; se a extensão precisar enviar um cabeçalho de API a um endpoint SearXNG personalizado, configure `SEARXNG_KEY` no ambiente do processo Pi também.

## Diagnóstico

- Execute `/web_search` para verificar provedores e status de instalação do renderer. O resumo mostra somente um prefixo da chave.
- Se SearXNG foi iniciado após o probe inicial do processo, reinicie o Pi para limpar o cache desse probe.
- Se a coleta retorna HTML sem conteúdo de SPA, veja o modo do renderer e use `/web_search config renderer status`.
- Se um PDF/imagem não tiver arquivo `.txt`, confira a nota retornada e a disponibilidade dos helpers de `pi-document`.

## Testes

Na raiz do repositório:

```bash
npm run test:websearch
```
