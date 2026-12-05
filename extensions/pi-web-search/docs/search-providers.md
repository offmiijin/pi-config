# Provedores e cascata de busca

A função `search()` tenta os engines em sequência e retorna assim que um deles fornece resultados. A ordem implementada é:

1. **SearXNG** — URL configurada ou padrão `http://localhost:4000`. Se não houver URL/chave configurada, um probe local com timeout de 3 segundos verifica se o serviço está acessível; o resultado desse probe fica em cache no processo.
2. **Tavily** — requer `TAVILY_API_KEY` ou chave salva na configuração.
3. **Exa** — requer `EXA_API_KEY` ou chave salva na configuração.
4. **Serper.dev** — requer `SERPER_API_KEY` ou chave salva na configuração.

Os provedores cloud solicitam até 10 resultados por consulta. O formato comum de cada resultado é `title`, `url` e `snippet`. `web_search` apresenta título e URL; os trechos ficam disponíveis nos detalhes do resultado. A tool não baixa o conteúdo integral das páginas.

## Fallback e erros

- Erros ou ausência de resultados em um provedor não encerram a cascata: a próxima engine é tentada.
- Se uma engine posterior retorna resultados, os erros anteriores podem aparecer como nota de diagnóstico.
- Se nenhuma retorna resultados, a resposta inclui os erros e orientações de configuração.
- SearXNG tenta primeiro a API JSON. Se o endpoint responder com HTML, há uma tentativa de extrair links dos resultados HTML; a recomendação é manter `json` em `search.formats`.
- O probe de SearXNG é armazenado em cache durante o processo. Reinicie o processo do Pi para refazer o probe se o serviço foi ligado depois de uma falha inicial.

## Configuração por provedor

| Provedor | Configuração |
|---|---|
| SearXNG | `SEARXNG_URL` para URL, opcionalmente `SEARXNG_KEY`; sem URL usa `http://localhost:4000`. A chave, quando informada, é enviada no cabeçalho `X-API-Key`. |
| Tavily | `TAVILY_API_KEY` |
| Exa | `EXA_API_KEY` |
| Serper.dev | `SERPER_API_KEY` |

As variáveis de ambiente têm precedência sobre as chaves correspondentes em `~/.config/pi-web-search/config.json`. Também é possível salvar a configuração com `/web_search config <provider> <key>`. Consulte [Configuração e operação](configuration-and-operations.md) para detalhes de armazenamento e uso do SearXNG local.

## Validação de configuração

Ao salvar uma chave com `/web_search config`, a extensão faz uma validação imediata: para Tavily, Exa e Serper.dev, executa uma consulta real de teste; para SearXNG, verifica se o endpoint responde. A chave é salva antes do resultado da validação, então uma falha de teste não apaga o valor configurado. A consulta de validação cloud pode consumir uma chamada do plano do provedor.
