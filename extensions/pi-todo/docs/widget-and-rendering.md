# Widget e renderização

A apresentação da lista é implementada por `widget.ts` e `render.ts`, e a tool usa os mesmos helpers para renderizar resultados no histórico.

## Widget acima do editor

O widget é registrado com o identificador `pi-todo` e a posição `aboveEditor`. Se a extensão não tem UI, nenhuma alteração visual é tentada. Quando a lista fica vazia, o widget é removido.

O widget mostra no máximo cinco tarefas, a partir da primeira que ainda não está `done`. Conforme tarefas são concluídas, a janela desliza para exibir as próximas; se houver itens adicionais depois da janela, aparece `+ N todos`. Cada mutação válida recria o widget com o estado atual.

## Resultado da tool

`todo list` apresenta todas as tarefas quando o resultado está expandido. Na apresentação compacta, mostra até cinco itens e indica quantos não foram exibidos. A mesma função escolhe a janela a partir da primeira tarefa incompleta.

`render.ts` usa uma bolinha colorida para cada status: cinza para `pending`, amarelo para `in-progress` e `error`, e verde para `done`. O texto de tarefas concluídas aparece em tom atenuado.

## Conclusão da lista

Quando uma atualização deixa uma lista não vazia inteiramente em `done`, a tool gera um resumo com cada tarefa concluída e o publica no histórico como mensagem customizada `todo_report`. O conteúdo também é devolvido no resultado da tool. Em seguida, a lista e o widget são limpos automaticamente.
