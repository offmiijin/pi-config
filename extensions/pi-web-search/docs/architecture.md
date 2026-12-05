# Arquitetura e fluxo das tools

O ponto de entrada `index.ts` registra o comando `/web_search`, as tools `web_search` e `web_fetch`, integra `web_agent` e acrescenta orientações operacionais ao system prompt do agente. Também acompanha eventos do `pi-sandbox` para localizar o workspace efetivo e encerra o processo compartilhado do renderer no desligamento da sessão.

## Fluxo principal

```text
pedido de pesquisa
  → web_search (search.ts)
      → SearXNG → Tavily → Exa → Serper.dev
      → primeiro provedor com resultados
  → web_fetch (fetch.ts)
      → valida URL e redirects
      → coleta HTML ou binário
      → HTML → Markdown / extração de texto de PDF e imagem
      → .sandbox-cache/fetch/page_<id-da-sessão>/
  → read para examinar os arquivos salvos
```

A busca retorna metadados (título, URL e trecho do resultado quando disponível), não o conteúdo completo da página. A coleta é uma etapa separada; o conteúdo é salvo no workspace e pode ser lido com `read`.

## Responsabilidade de cada módulo

| Módulo | Responsabilidade |
|---|---|
| `index.ts` | Registro de tools/comando, instruções no prompt, avisos de inicialização e integração com o workspace do sandbox. |
| `search.ts` e `engines/` | Seleção em cascata e chamadas aos provedores de pesquisa. |
| `fetch.ts` e `url-safety.ts` | Coleta HTTP, validação do destino e redirects, persistência de arquivos e extração de texto de certos binários. |
| `html-to-markdown/` | Sanitização e conversão de HTML estático para Markdown. |
| `renderer-client.ts`, `renderer-install.ts` e `renderer/` | Processo Python persistente local que executa Playwright/Chromium para renderizar páginas que dependem de JavaScript. |
| `agent.ts` | Rastreamento em memória das consultas, URLs descobertas e coletas da pesquisa ativa. |
| `config.ts` | Leitura de variáveis de ambiente e configuração local, além do resumo exibido por `/web_search`. |

## `web_agent`

`web_agent({ goal })` inicia uma pesquisa acompanhada. Chamadas posteriores com o mesmo objetivo preservam o estado; um objetivo diferente inicia um estado novo. A tool observa eventos das chamadas a `web_search` e `web_fetch`, lista os resultados e URLs descobertas e sugere os próximos passos. Chamá-la sem `goal` consulta o estado atual.

A tool não faz chamadas de busca ou coleta por conta própria, não sintetiza as fontes e não persiste o estado em arquivos. O agente deve chamar `web_search` e `web_fetch` separadamente e, ao terminar, resumir as evidências para o usuário.

## Integração com o sandbox

`web_fetch` escolhe o diretório de trabalho nesta ordem: workspace anunciado pelo evento do `pi-sandbox`, `cwd` do contexto da tool ou diretório corrente do processo. O resultado fica sob `.sandbox-cache/fetch/`, local que pode ser acessado pelo `read`/`ls` no workspace montado pelo sandbox. O subdiretório `page_<id>` é compartilhado pelas chamadas de coleta da mesma sessão do Pi.

## Inicialização

No primeiro início do processo, a extensão verifica se há provedores configurados ou se SearXNG responde no endereço local padrão. Se nada estiver disponível, exibe um aviso com as opções de configuração (quando a sessão oferece UI). As instruções de pesquisa são adicionadas ao system prompt, sem exigir uma skill carregada à parte.
