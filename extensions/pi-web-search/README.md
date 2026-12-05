# pi-web-search

Extensão do Pi para pesquisar a web, coletar páginas e guardar o conteúdo no workspace da sessão. Ela registra três tools: `web_search`, `web_fetch` e `web_agent`.

## Como funciona

```text
web_search → URLs e títulos
     ↓
web_fetch → páginas HTML convertidas para Markdown e arquivos baixados
     ↓
read → leitura dos arquivos no workspace

web_agent acompanha consultas, URLs descobertas e coletas durante uma pesquisa
```

`web_search` tenta os provedores nesta ordem: SearXNG local → Tavily → Exa → Serper.dev. Usa o primeiro que retornar resultados. `web_fetch` baixa URLs em paralelo e salva os arquivos em `.sandbox-cache/fetch/page_<id-da-sessão>/` no workspace atual. Em uma sessão integrada ao `pi-sandbox`, o diretório fica no workspace efetivo do sandbox, acessível pelas tools `read` e `ls`.

## Tools

| Tool | Função |
|---|---|
| `web_search` | Pesquisa uma consulta e retorna até 10 resultados com título e URL. Chame novamente com consultas diferentes para ampliar as fontes. |
| `web_fetch` | Coleta URLs, converte HTML para Markdown e salva conteúdo binário como arquivo. Não retorna o corpo completo na resposta: use `read` nos arquivos informados. |
| `web_agent` | Inicia ou consulta o estado de uma pesquisa com objetivo; acompanha automaticamente chamadas a `web_search` e `web_fetch`, mas não executa buscas por conta própria. |

Exemplo de fluxo: pesquise com termos específicos, envie as URLs relevantes em uma chamada a `web_fetch`, depois leia os arquivos indicados. Para uma pesquisa acompanhada, chame `web_agent` com `goal`, faça as buscas/coletas e consulte `web_agent` sem argumentos para ver o estado e as próximas sugestões.

## Configuração rápida

Configure uma chave com o comando `/web_search config <provider> <key>` ou disponibilize a variável de ambiente correspondente ao processo do Pi:

```text
/web_search config tavily <chave>
/web_search config exa <chave>
/web_search config serper <chave>
```

SearXNG é opcional e pode rodar localmente com Docker Compose, na porta `4000`. Sem chave de API, também é possível configurar um SearXNG próprio com `/web_search config searxng-url <url>`.

`/web_search` ou `/web_search help` mostra o resumo da configuração. Consulte [Configuração e operação](docs/configuration-and-operations.md) para variáveis, armazenamento de credenciais e instruções do SearXNG.

## Renderer opcional para páginas com JavaScript

Por padrão, o modo `auto` tenta detectar shells de SPA e usa um renderer local com Python, Playwright e Chromium quando necessário. Se ele não estiver disponível, a extensão mantém o HTML estático e informa o fallback. Instale e valide com:

```text
/web_search config renderer install
/web_search config renderer status
```

Os modos `auto` (padrão), `never` e `required` controlam o uso do renderer. Veja [Coleta e renderer](docs/fetch-and-renderer.md).

## Requisitos e testes

- Node.js `>=24` e as dependências npm do repositório.
- Docker é necessário somente para executar o SearXNG local.
- Python 3, suporte a `venv`, Playwright e Chromium são necessários somente para o renderer opcional.

Na raiz do repositório:

```bash
npm run test:websearch
```

## Documentação dos módulos

- [Arquitetura e fluxo das tools](docs/architecture.md)
- [Provedores e cascata de busca](docs/search-providers.md)
- [Coleta de páginas, segurança de URL e renderer](docs/fetch-and-renderer.md)
- [Conversão de HTML para Markdown](docs/html-to-markdown.md)
- [Configuração, SearXNG e operação](docs/configuration-and-operations.md)
- [Índice da documentação](docs/README.md)
