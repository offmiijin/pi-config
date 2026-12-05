# Tools e comandos

As tools abaixo são registradas diretamente no Pi. `memory_save`, `memory_decay` e os commits da extração atualizam o Markdown canônico, sincronizam o índice quando disponível, tentam registrar a mutação no Git aninhado e invalidam o índice do system prompt.

| Tool | Parâmetros/ação | Comportamento |
|---|---|---|
| `memory_search` | `query` (mínimo cinco termos específicos), `scope`, `type`, `min_confidence`, `limit` | Busca via FTS5/BM25 com fallback `ripgrep`; scope padrão `all` (globais + projeto ativo). |
| `memory_read` | `path` retornado por `memory_search` | Lê o Markdown completo de uma memória ativa; rejeita caminhos absolutos ou traversal. |
| `memory_save` | `type`, `context`, `title`, `content`, `scope`; opcional `summary`, `tags`, `confidence`, `supersedes`, `retention_policy` | Cria ou consolida snapshot. Confiança aceita de `0.5` a `0.9` (padrão `0.5`); o default de retenção é `protected` para `_rules`, `normal` para os demais. |
| `memory_decay` | `context`, `delta`; opcionais `scope`, `type`, `reason`, `move_to_supersedes` | Reduz confiança manualmente ou move a memória para `.supersedes/`. Se a confiança chega a zero, também move. Use `scope` e `type` juntos para desambiguar. |
| `memory_extract` | Sem parâmetros | Normaliza pendências e enfileira jobs da sessão atual; retorna IDs sem aguardar LLM, revisão ou commit. |
| `memory_status` | Sem parâmetros | Mostra episódios por estado, evidências, jobs, tokens da última extração, candidatos e sessões pendentes; inclui métricas de retenção quando ativa. |
| `memory_retention` | `action`: `status`, `preview` ou `run` | Mostra métricas, calcula um dry-run sem gravação ou força o sweep. Com a flag atual desligada, informa que a retenção está desativada. |
| `memory_git` | `action`: `status`, `log`, `diff`, `show` ou `grep`; argumentos adicionais conforme a ação | Consulta somente leitura do repositório Git aninhado. `show` requer `ref` e `path`; `grep` requer `query`. Saída é limitada a 20 mil caracteres. |

### Boas práticas

- Antes de salvar algo que já possa existir, procure com `memory_search` e reutilize a context key existente; use `supersedes` quando uma chave diferente ficar obsoleta.
- Escreva título, conteúdo, tags e resumo em PT-BR. O resumo deve descrever o estado atual da memória, não um histórico de alterações.
- Use `memory_read` somente quando o resultado da busca não trouxer detalhe suficiente.
- A extração automática não grava globais; para conhecimento compartilhado, use `memory_save` manualmente com `scope: "global"`.
- `memory_decay` é ajuste factual manual; `memory_retention` é relevância por inatividade e não substitui a primeira.

## Comando `/memory`

- `/memory info` envia um relatório de diagnóstico com estado do modelo, autenticação reutilizada do Pi, pipeline, índice, episódios, jobs, worker, pendências e retenção.
- `/memory config` abre um menu. `Model processor` permite escolher um modelo disponível e autenticado. `Seguir modelo atual` remove o override e volta a resolver o par padrão em `settings.json`.
- Outros argumentos mostram a orientação de uso. A extensão também fornece autocomplete para `info` e `config`.

O arquivo `memory-config.json` guarda apenas `provider` e `id` do override, não credenciais. As regras de resolução estão em [Configuração e operação](configuration-and-operations.md).
