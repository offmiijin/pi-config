# Documentação do pi-web-search

Referência dos módulos que compõem a extensão:

- [Arquitetura e fluxo das tools](architecture.md) — registro, ciclo de pesquisa e estado mantido por `web_agent`.
- [Provedores e cascata de busca](search-providers.md) — ordem de fallback, resultados e validação dos provedores.
- [Coleta e renderer](fetch-and-renderer.md) — downloads, arquivos de saída, proteção de URLs e renderização opcional de JavaScript.
- [Conversão HTML → Markdown](html-to-markdown.md) — seleção de conteúdo, sanitização e regras do conversor.
- [Configuração e operação](configuration-and-operations.md) — credenciais, variáveis de ambiente, comandos, SearXNG e testes.

Para uma visão geral e exemplos de uso, comece pelo [README da extensão](../README.md).
