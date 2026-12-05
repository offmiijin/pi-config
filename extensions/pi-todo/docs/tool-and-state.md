# Tool, estado e regras de transição

`tools.ts` registra uma única tool, `todo`, cujo parâmetro `action` aceita `list`, `add`, `update` ou `clear`. A execução é `sequential`: chamadas irmãs são serializadas para que atualizações consecutivas observem o estado produzido pela chamada anterior.

## Ações

| Ação | Campos | Regras |
|---|---|---|
| `list` | nenhum | Lê o estado atual sem modificá-lo. |
| `add` | `texts: string[]` | Exige ao menos uma descrição. Remove espaços externos e rejeita a operação inteira se algum texto ficar vazio. IDs são monotônicos, começando em 1; as tarefas novas começam em `pending`. |
| `update` | `id: number`, `status`; opcional `error: string` | Exige ID existente e status conhecido. Só permite atualizar a primeira tarefa que não está `done`. O status `error` requer um motivo não vazio. |
| `clear` | nenhum | Remove todos os itens e reinicia `nextId` em 1. |

Uma operação inválida retorna um erro com o snapshot do estado atual, sem aplicar uma mutação parcial.

## Status e ordem

Os status são definidos em `types.ts`:

- `pending`: tarefa ainda não iniciada;
- `in-progress`: tarefa ativa;
- `done`: tarefa concluída;
- `error`: etapa bloqueada por uma falha, com o motivo guardado no item.

A lista preserva a ordem de criação e só a primeira tarefa não concluída pode ser atualizada. Assim, itens posteriores não podem avançar enquanto uma tarefa anterior estiver em `pending`, `in-progress` ou `error`. Itens `done` não podem ser reabertos.

A primeira tarefa não concluída pode ser corrigida para `pending`, `in-progress` ou `done`; ao atualizar para `error`, é obrigatório fornecer o motivo. Ao sair de `error`, o campo `error` é removido. Ao marcar todas as tarefas como `done`, `tools.ts` emite o resumo final e limpa a lista automaticamente.

## Estado e cópias

`state.ts` contém operações imutáveis: elas devolvem um novo `TodoState` em vez de alterar a lista original. `snapshot` também cria cópias dos itens antes de persistir os dados em `details`. As invariantes estruturais completas estão documentadas em `types.ts`.
