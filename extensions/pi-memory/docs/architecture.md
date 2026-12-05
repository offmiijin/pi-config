# Arquitetura e ciclo de vida

`index.ts` é o ponto de entrada da extensão. Ele conecta eventos do Pi aos módulos de captura, pipeline, arquivos de memória, índice, worker e tools. A extração e a busca usam bancos e responsabilidades distintos.

## Fluxo resumido

```text
sessão JSONL do Pi
   │ agent_settled (fim do turno; sem LLM)
   ▼
episódio → evidências normalizadas → .pipeline.sqlite
   │ session_compact / próximo session_start / memory_extract
   ▼
job(s) em chunks → worker assíncrono → extração e validação por LLM
   ▼
Markdown canônico → sincronização de .index.sqlite → commit no Git aninhado
```

`agent_settled` apenas registra o intervalo do turno e, quando a sessão está disponível no disco, normaliza suas evidências. Ele não agenda um job de LLM. Os pontos de consolidação são:

| Evento/ação | Comportamento |
|---|---|
| `session_compact` | Normaliza pendências e enfileira imediatamente jobs `compact` para os episódios da sessão atual. |
| `session_shutdown` | Normaliza o que for possível e marca a sessão como pendente; não aguarda nem chama o LLM. |
| Próximo `session_start` | Reivindica sessões pendentes e cria jobs `session`; o worker processa em background. |
| `memory_extract` | Enfileira jobs `manual` para os episódios normalizados da sessão atual e retorna sem esperar o processamento. |

As sessões são divididas em chunks com alvo aproximado de 12 mil tokens e limite de 18 mil, respeitando a fronteira de episódios. Jobs do mesmo fluxo são processados sequencialmente.

## Inicialização e troca de projeto

No `session_start`, a extensão:

1. Identifica o projeto pela URL `origin` do Git, normalizada como `host_user_repo`; se não houver remote utilizável, usa um identificador derivado do caminho de trabalho.
2. Cria os diretórios de memória, inicializa o repositório Git aninhado e migra arquivos legados para snapshots v2; depois atribui `memory_id` e `retention_policy` às memórias sem esses campos (frontmatter v3).
3. Abre e sincroniza o índice FTS5 e o banco operacional do pipeline.
4. Recupera jobs interrompidos, normaliza episódios pendentes, reivindica sessões pendentes e inicia o worker para o projeto atual.
5. Inicializa retenção apenas quando `RETENTION_ENABLED` estiver habilitado no código (o valor atual é `false`).

Ao mudar o diretório/projeto via `session_tree`, o worker passa a processar o novo projeto e aborta uma chamada em voo do anterior; o índice sincroniza os dados globais e do novo projeto. No shutdown, a extensão registra a pendência de consolidação, para o scheduler de retenção se ativo, fecha os recursos e interrompe o worker.

## Escopos

- `global`: conhecimento compartilhado, armazenado sob `_global/`.
- `project`: conhecimento de um repositório/projeto, armazenado sob `projects/<projectId>/`.
- Buscas `all` incluem apenas memórias globais e do projeto ativo, nunca as de outros projetos.
- A extração automática é estritamente `project`; a criação e manutenção de memória global são operações manuais.

## Bancos e fonte da verdade

| Arquivo | Responsabilidade | Natureza |
|---|---|---|
| `memories/.pipeline.sqlite` | Episódios, evidências, jobs, candidatos e sessões pendentes. | Estado operacional da extração. |
| `memories/.index.sqlite` | Metadados e FTS5/BM25 dos arquivos ativos. | Índice derivado e reconstruível; Markdown é canônico. |
| `memories/.retention.sqlite` | Atividade de uso e scores de retenção. | Banco derivado, usado somente quando a retenção está habilitada. |
| `memories/**/*.md` | Memórias e arquivos de histórico/substituição. | Conteúdo canônico. |
| `memories/.git/` | Histórico de mutações das memórias. | Repositório Git aninhado, independente do repositório de código. |

Node usa `node:sqlite` e Bun usa `bun:sqlite`, escolhidos em runtime. Os bancos usam WAL e `busy_timeout`; uma falha de abertura do índice degrada a busca para `ripgrep`, e indisponibilidade do pipeline desativa a captura/consolidação sem derrubar a sessão.

Mais detalhes: [Captura e extração](capture-and-extraction.md), [Arquivos e versionamento](memory-files-and-versioning.md), [Busca](search.md) e [Configuração e operação](configuration-and-operations.md).
