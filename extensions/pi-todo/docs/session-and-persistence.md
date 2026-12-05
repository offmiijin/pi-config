# Snapshots e reconstrução da sessão

O estado de `pi-todo` é persistido como snapshots no histórico da sessão do Pi, e não em um arquivo independente. Isso permite que a lista acompanhe o contexto da conversa e não misture estados de branches diferentes.

## Onde os snapshots são registrados

- Cada resultado da tool `todo` carrega em `details` um snapshot completo: `items` e `nextId`, além da ação e de eventual erro de operação.
- Quando uma falha externa muda automaticamente uma tarefa para `error`, `errors.ts` grava um snapshot como entrada customizada `pi-todo-state`.

## Reconstrução

Em `session_start` e `session_tree`, `index.ts` lê a branch atual do `sessionManager` e chama `reconstructState`.

`reconstruct.ts` percorre as entradas em ordem e considera os resultados da tool `todo` e as entradas `pi-todo-state`. Antes de aceitar um snapshot, normaliza e verifica sua estrutura e as invariantes do domínio. Um snapshot inválido é ignorado: a reconstrução conserva o último snapshot válido anterior. Se nenhum snapshot válido existir, o estado volta a vazio.

Como a reconstrução considera somente a branch fornecida pelo Pi:

- retomar ou reiniciar a sessão recupera a lista registrada no histórico;
- criar um fork ou navegar pela árvore restaura o estado correspondente àquele ponto;
- snapshots de branches que não fazem parte do branch atual não substituem seu estado.

## Limites da persistência

A fonte persistida são as entradas da sessão. O holder em memória é apenas a cópia ativa usada pela tool e pelo widget. A limpeza manual ou automática também gera o estado vazio nos resultados da tool, permitindo que a reconstrução respeite a lista limpa.
