# Captura de sessões e extração

O pipeline transforma partes úteis das sessões do Pi em evidências, processa essas evidências em background e só então propõe memórias. A captura e a normalização são determinísticas; chamadas LLM acontecem nos jobs de consolidação.

## Captura de episódios

No evento `agent_settled`, a extensão usa o branch ativo da sessão: o episódio vai da mensagem mais recente do usuário até a folha do branch, incluindo retries e follow-ups daquele prompt. O conjunto de IDs de entrada gera um fingerprint para não duplicar o mesmo episódio se o evento for emitido novamente.

O episódio é inicialmente `pending`. A normalização lê o JSONL da sessão, reconstrói o branch e classifica as entradas. Se o arquivo ainda não estiver persistido ou o intervalo não puder ser encontrado, permanece `pending` para nova tentativa. Se não houver evidências úteis, vira `ignored`; com evidências, vira `normalized`.

## Evidências e sanitização

A classificação inclui, entre outros:

| Evidência | Conteúdo capturado |
|---|---|
| `prompt` / `correction` | Texto do usuário; padrões de correção elevam a prioridade. |
| `response` | Texto da resposta do assistente. |
| `code-change` | Metadados e trechos limitados de `edit`, `write` e `apply_patch`. |
| `command` | Comando e trecho final da saída de `bash`; erros recebem prioridade maior. |
| `research` | Consulta e títulos de resultado de `web_search`. |
| `memory-op` | Metadados de operações de memória relevantes. |
| `context` | Resumo de entradas de compactação/branch summary. |
| `tool` | Metadados compactos de outras tools, incluindo erros. |

Tools de leitura/navegação como `read`, `grep`, `find`, `ls` e `web_fetch` não geram evidência. Blocos de thinking e imagens também não são incluídos. Dentro de um episódio, repetições idênticas são deduplicadas e, para a mesma ferramenta/path editado, a evidência mais recente substitui a anterior.

Antes de persistir, o texto passa por sanitização de padrões comuns de credenciais (tokens, chaves, cabeçalhos de autorização, URLs com credenciais e chaves privadas PEM); valores reconhecidos são substituídos por `[REDACTED]`. Há limites de tamanho/orçamento para prompts, respostas e resultados de tools. Isso reduz exposição acidental, mas não é uma garantia de detecção de todo segredo possível.

## Jobs e worker

Os únicos gatilhos que criam jobs são `session_compact`, a reivindicação de sessões pendentes no próximo `session_start`, e a tool `memory_extract`. Os jobs de uma sessão são pré-vinculados aos episódios dos seus chunks, e o worker processa um job por vez para o projeto ativo. Jobs de outros projetos aguardam até que esse projeto esteja ativo.

Falhas transitórias são tentadas novamente com backoff inicial imediato, 30 segundos e 2 minutos (o último intervalo é reutilizado até o limite de tentativas); depois o job pode terminar em `dead_letter`. No início da sessão, jobs interrompidos em estados não terminais são recuperados e voltam à fila. A troca de projeto ou o shutdown aborta a chamada LLM em voo; o job pode ser retomado depois.

Estados de referência:

- Episódio: `pending` → `normalized` → `selected` → `processed`; sem evidência útil, `ignored`.
- Job: `queued` → `processing` → `done`; falha transitória passa por `retry`; falha após o limite termina em `dead_letter`.
- Candidato: `pending` → `committed` ou `rejected`.

`memory_status` mostra contagens desses estados, evidências, uso de tokens, sessões pendentes e candidatos em espera.

## Extração por modelo

O processor resolve o modelo configurado no momento de cada job. O prompt reúne evidências (limite configurado de 18 mil tokens), termos de busca derivados delas e memórias relacionadas do projeto/global via FTS5 (até oito resultados; contexto limitado a cinco mil tokens). O modelo deve retornar JSON conforme o schema da extensão, em PT-BR e com `evidence_ids` que apontem para evidências do job.

A resposta precisa ser JSON válido e passar pelo schema; resposta vazia ou inválida é erro retryável, não uma extração bem-sucedida vazia. Os tipos válidos são `_rules`, `decisions`, `gotchas`, `lessons` e `patterns`. Ações propostas: `create`, `update`, `supersede` ou `ignore`.

A extração automática só grava no escopo `project`; candidatos globais e alterações que toquem memórias globais são rejeitados. A gravação usa o `projectId` do job, mesmo que o usuário tenha trocado de projeto durante a execução.

## Validação, revisão e commit

Antes da gravação, a extensão limita candidatos a oito por job e aplica validações determinísticas: tipo e escopo, confiança, conteúdo, chave de contexto, segredos, evidências e compatibilidade da ação com a memória existente. Conhecimento sem evidência referenciável não é aceito.

Candidatos de `_rules`, ações `supersede`, atualizações de memórias existentes, avisos não fatais e confiança inferior a `0.75` seguem para revisão condicional pelo mesmo modelo. O revisor pode aceitar, modificar ou rejeitar. Qualquer modificação é validada novamente antes do commit. Os demais candidatos válidos podem ser aceitos automaticamente. Falha de revisão ou de commit mantém o candidato pendente e faz o job ser tentado novamente.

No commit, a memória é escrita como snapshot Markdown; índice e Git são atualizados em seguida. Falha no índice não reverte o Markdown canônico. Veja [Arquivos, snapshots e versionamento](memory-files-and-versioning.md).
