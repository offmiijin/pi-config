# pi-todo

Extensão do Pi para organizar trabalhos extensos em tarefas ordenadas. Ela oferece a tool `todo`, um widget acima do editor e persistência do estado no histórico da sessão, para que a lista acompanhe retomadas e navegação entre branches da conversa.

## O que faz

- Cria e atualiza tarefas com os status `pending`, `in-progress`, `done` e `error`.
- Exige execução na ordem de criação: só a primeira tarefa ainda não concluída pode ser atualizada.
- Marca automaticamente a tarefa ativa como `error` quando uma ferramenta diferente de `todo` falha.
- Mostra até cinco tarefas em uma janela deslizante no widget e nos resultados compactos da tool.
- Reconstrói o estado a partir dos snapshots registrados no branch atual da sessão.
- Ao concluir todas as tarefas, exibe um resumo no histórico e limpa a lista automaticamente.

## Uso

A extensão registra uma única tool, `todo`, com estas ações:

| Ação | Parâmetros | Comportamento |
|---|---|---|
| `list` | — | Retorna o estado atual. A apresentação compacta mostra até cinco tarefas; o resultado expandido mostra a lista toda. |
| `add` | `texts: string[]` | Adiciona uma ou mais tarefas `pending`. Todas as descrições precisam ser não vazias; se uma for inválida, a operação inteira é rejeitada. |
| `update` | `id`, `status`; `error` opcional | Atualiza a primeira tarefa não concluída. Ao definir `status: "error"`, informe também o motivo em `error`. |
| `clear` | — | Descarta todas as tarefas e reinicia a numeração de IDs em 1. |

A tool executa em modo `sequential`, evitando corridas entre chamadas irmãs no mesmo turno. Tarefas são processadas na ordem em que foram adicionadas: uma tarefa posterior não pode ser iniciada ou alterada enquanto uma anterior não estiver `done`. Uma tarefa `done` não pode ser reaberta. Para retomar uma tarefa em `error`, atualize-a para `in-progress` ou `pending`; a mensagem de erro é removida ao sair desse status.

Quando uma ferramenta falha enquanto há uma tarefa `in-progress`, essa tarefa passa a `error` automaticamente. A falha da própria tool `todo` não ativa essa regra. Veja [Erros automáticos](docs/automatic-errors.md).

## Estado e interface

Os snapshots ficam no histórico da sessão, não em um arquivo independente. Ao iniciar ou navegar pela árvore da sessão, a extensão reconstrói o estado usando o último snapshot válido do branch atual; dados inválidos são ignorados. Isso permite que `/resume`, forks e navegação reflitam o ponto correto da conversa.

O widget acima do editor acompanha a primeira tarefa ainda não concluída e exibe até cinco itens. A lista também é mostrada no resultado de `todo list`. Quando todas as tarefas ficam `done`, a extensão publica um resumo `todo_report` no histórico e limpa a lista e o widget.

## Documentação dos módulos

- [Arquitetura e ciclo de vida](docs/architecture.md)
- [Tool, estado e regras de transição](docs/tool-and-state.md)
- [Snapshots e reconstrução da sessão](docs/session-and-persistence.md)
- [Widget e renderização](docs/widget-and-rendering.md)
- [Detecção automática de erros](docs/automatic-errors.md)
- [Índice dos documentos e mapa do código](docs/README.md)

## Desenvolvimento

A extensão requer Node.js `>=24`. Na raiz do projeto, execute a suíte dedicada com `npm run test:todo`. Os scripts locais de teste e typecheck são:

```bash
cd extensions/pi-todo
npm test
npm run typecheck
```

Os testes da extensão cobrem estado e transições, validação e reconstrução de snapshots, tool, widget, renderização, erros automáticos e registro dos eventos de sessão.
