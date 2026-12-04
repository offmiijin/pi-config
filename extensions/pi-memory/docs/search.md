# Busca e índice

A busca combina um índice SQLite FTS5/BM25 derivado dos Markdown ativos e um fallback via `ripgrep`. O conteúdo dos arquivos, não o banco, continua sendo a fonte da verdade.

## Índice FTS5

No início da sessão, `MemoryIndex` abre `memories/.index.sqlite` e sincroniza os arquivos ativos do projeto. Arquivos novos, editados manualmente ou removidos são reconciliados; um índice ausente ou com schema antigo é reconstruído a partir dos Markdown. Escritas pelas tools sincronizam o índice depois de gravar o arquivo. Se uma sincronização falhar, a memória salva não é revertida e a próxima inicialização pode reconstruir o índice.

A tabela FTS indexa título, resumo, tags, corpo e uma forma normalizada que separa componentes de identificadores (`snake_case`, hífens, pontos e barras). A consulta combina termos com semântica OR; a correspondência é por prefixo de token, e frases com espaços são tratadas como frases. O ranking BM25 pondera título (8), resumo (4), tags (2), corpo (1) e texto normalizado (0.5). Em empates, usa confiança, retenção, atualização e caminho, nessa ordem.

## Parâmetros de `memory_search`

- `query` é obrigatório e exige ao menos cinco palavras-chave específicas ou frases curtas em PT-BR; não use pergunta longa.
- `scope`: `global`, `project` ou `all` (padrão). `all` significa globais mais o projeto ativo.
- `type`: opcional, um dos cinco tipos de memória.
- `min_confidence` e `limit` são filtros opcionais; o limite padrão é 10.
- Após cinco buscas seguidas sem resultados, a tool informa que se deve abandonar a busca de memórias e continuar no código. Um resultado encontrado zera o contador.

Resultados SQLite incluem caminho relativo `memories/...`, confiança, atualização, metadados e trecho relevante. Use esse caminho com `memory_read` quando o trecho ou resumo não bastar; `memory_read` só aceita caminho relativo seguro de uma memória ativa e retorna o Markdown integral, incluindo frontmatter.

## Fallback ripgrep

Se o índice não abrir/não estiver sincronizado, ou se uma consulta SQLite falhar, `memory_search` tenta `ripgrep`. O fallback aplica escopo, tipo, confiança e limite, mas não possui o mesmo ranking BM25/snippet do índice. A tool só retorna erro se as engines SQLite e ripgrep falharem; se `rg` não estiver instalado, o diagnóstico informa isso.

## Índice no system prompt

No evento `before_agent_start`, a extensão acrescenta um resumo compacto das memórias ativas: as 15 mais recentes e contagens por escopo/tipo, além do total. Isso não substitui `memory_search`: use a busca para localizar conteúdo específico. O texto fica em cache na sessão e é invalidado após mutações de memória.

## Uso e retenção

Quando a retenção está habilitada, resultados reais de `memory_search` e leituras por `memory_read` registram atividade no banco separado `.retention.sqlite`; buscas sem resultado e consultas internas do pipeline não contam. O score operacional pode então funcionar como critério secundário de ranking. Atualmente a retenção está desativada por padrão. Veja [Arquivos e versionamento](memory-files-and-versioning.md).
