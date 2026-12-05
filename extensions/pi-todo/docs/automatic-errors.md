# Detecção automática de erros

`errors.ts` registra o evento `tool_execution_end`. Se uma ferramenta diferente de `todo` termina com `isError` enquanto existe uma tarefa `in-progress`, a extensão atualiza essa tarefa para `error` e guarda um motivo legível.

## Motivo e persistência

O motivo inclui o nome da ferramenta e, quando disponível, o texto do primeiro bloco textual do resultado. Esse trecho é limitado a 200 caracteres. A mudança atualiza o estado compartilhado, grava um snapshot na sessão como entrada customizada `pi-todo-state` e atualiza o widget.

A própria tool `todo` não dispara essa regra: erros de parâmetros ou de operação não representam falha na execução da etapa. Se não há tarefa `in-progress`, uma falha de ferramenta também não muda o estado da lista.

## Erros concorrentes e retomada

Se várias ferramentas falharem enquanto uma tarefa está ativa, a primeira falha observada a marca como `error`. As falhas subsequentes são ignoradas porque já não há tarefa `in-progress`.

Depois de corrigir o problema, atualize a tarefa que está em `error` para `in-progress` para continuar ou para `pending` para deixá-la aguardando. A mensagem de erro é removida ao sair de `error`. Como a transição foi gravada no histórico, ela também é recuperada ao retomar a sessão ou navegar pela árvore.
