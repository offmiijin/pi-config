# Arquitetura e ciclo de vida

A extensão é composta em `index.ts`. O estado da lista vive em memória enquanto a sessão está ativa, mas é refeito a partir do histórico do Pi quando a sessão começa ou quando o branch/histórico selecionado muda.

## Inicialização

Ao carregar a extensão, `index.ts`:

1. cria um holder contendo o estado inicial vazio (`items: []`, `nextId: 1`);
2. registra a tool `todo` por meio de `registerTodoTool`;
3. registra `registerAutoError`, que observa falhas de outras ferramentas;
4. registra `session_start` e `session_tree` para reconstruir o estado e atualizar o widget.

A leitura da branch e a atualização do widget são protegidas contra exceções para que uma sessão indisponível ou sem UI não impeça o carregamento da extensão.

## Operação de uma mutação

A tool passa as ações à lógica pura de `state.ts`. Uma mutação válida atualiza o holder e tenta atualizar o widget; o resultado contém uma cópia do estado em `details`, que fica registrada no histórico da sessão. O modo `sequential` impede concorrência entre execuções da tool no mesmo turno.

A exceção ao snapshot incluído em resultado da tool é a transição automática de erro: `errors.ts` acrescenta uma entrada customizada à sessão, com o estado atualizado. A lógica de reconstrução reconhece ambos os formatos.

## Responsabilidade por módulo

- `index.ts`: conecta API da extensão, estado, eventos e UI.
- `state.ts`: aplica transições sem acessar sessão ou interface.
- `tools.ts`: valida parâmetros da tool, coordena mutações e prepara resultados.
- `reconstruct.ts`: valida snapshots do histórico e recompõe o estado.
- `errors.ts`: observa `tool_execution_end` e marca a tarefa ativa quando uma operação externa falha.
- `widget.ts` e `render.ts`: desenham a lista na interface e no histórico.

Para os contratos de tarefas, veja [Tool, estado e regras de transição](tool-and-state.md). Para o ciclo de persistência, veja [Snapshots e reconstrução da sessão](session-and-persistence.md).
