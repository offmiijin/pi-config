# Arquivos, snapshots e versionamento

Os arquivos Markdown ativos são a fonte canônica das memórias. O índice SQLite e o banco de atividade são derivados; removê-los não remove o conhecimento e permite reconstrução a partir dos arquivos.

## Organização

Os tipos aceitos são `_rules`, `decisions`, `gotchas`, `lessons` e `patterns`.

```text
memories/
├── _global/<tipo>/<contexto>.md
├── projects/<projectId>/<tipo>/<contexto>.md
├── .history/<mesmo-caminho-da-memória-ativa>.md
├── .supersedes/<mesmo-caminho-da-memória-original>.md
├── .git/                       # repositório Git aninhado
├── .pipeline.sqlite            # operacional
├── .index.sqlite               # índice FTS5 derivado
└── .retention.sqlite           # atividade, apenas se retenção habilitada
```

O contexto identifica o arquivo; nomes de arquivo são normalizados para minúsculas, com caracteres não alfanuméricos convertidos em hífens. Escopo, tipo e contexto formam a referência completa da memória.

## Formato e consolidação

Cada arquivo ativo contém frontmatter e um corpo Markdown autocontido. O frontmatter mantém campos como `context`, `type`, `scope`, `revision`, `created`, `updated`, `confidence`, `memory_id`, `retention_policy`, `tags`, `summary` e `evidence` quando aplicáveis. `summary` descreve o estado atual e ajuda a busca/deduplicação; evidências registram IDs do pipeline que sustentam uma extração.

`memory_save` e o commit do pipeline gravam snapshots: uma atualização reescreve o estado atual, não acrescenta uma nova nota ao final. A escrita é feita em arquivo temporário seguido de rename atômico. Para uma consolidação no mesmo caminho, a versão imediatamente anterior é copiada para `.history/` e a `revision` é incrementada. `.history/` mantém uma única revisão anterior por caminho; a cadeia completa de alterações fica no Git.

Se uma memória for substituída por outra chave (`supersedes`), a antiga é copiada para `.supersedes/` com metadados de substituição e removida dos arquivos ativos. Referências explícitas podem usar `scope/tipo/contexto`, por exemplo `project/decisions/cache-sessao`, para evitar ambiguidade.

## Confiança e retenção

`confidence` representa confiança factual. `memory_decay` é uma ação manual que reduz esse valor; se chegar a zero, ou se a tool pedir movimento direto, a memória vai para `.supersedes/`.

Retenção por inatividade é distinta: o `retention_score` representa relevância operacional de uso e afeta apenas a ordenação da busca. Quando habilitada, `memory_search` com resultados e `memory_read` registram uso no `.retention.sqlite`; um acesso reseta o score para `1.0`. O scheduler reconcilia arquivos ativos, recalcula os scores e aplica-os ao índice. O algoritmo tem carência de 30 dias, meia-vida de 90 dias e piso de `0.05`; políticas `protected` não decaem, e `_rules` recebe essa política por padrão.

A retenção está desativada no código por padrão (`RETENTION_ENABLED = false`). Mesmo quando habilitada, ela não reescreve Markdown, não altera `confidence` e não move memórias para `.supersedes/`. Consulte [Tools e comandos](tools-and-commands.md) para `memory_retention`.

## Migrações

No início da sessão, arquivos legados com entradas datadas são migrados do formato append v1 para snapshot v2: a última entrada torna-se o estado atual, e o arquivo completo anterior fica em `.history/`. Em seguida, a migração de metadados v3 adiciona `memory_id` e `retention_policy` onde ausentes, sem alterar `updated` ou `confidence`. Ambas são idempotentes.

## Repositório Git das memórias

`memories/` tem seu próprio repositório Git, independente do repositório do código. Ele é inicializado no `session_start`; se já houver arquivos, o primeiro commit cria um baseline. Mutação de memória tenta criar commit com os caminhos afetados (arquivo ativo e, conforme a operação, `.history/` ou `.supersedes/`). O formato da mensagem é:

```text
[<project-id>] mem(<global|projects>/<tipo>): <ação> <contexto>
```

A falha de Git não desfaz o Markdown já persistido; operações pendentes são mantidas para recuperação/diagnóstico. A tool `memory_git` permite inspeção, não restauração. Restaurações deliberadas devem ser feitas diretamente no repositório `memories/`.
