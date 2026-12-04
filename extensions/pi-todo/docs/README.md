# Documentação dos módulos

O [README da extensão](../README.md) apresenta o comportamento e o uso da tool `todo`. Estes documentos descrevem como a implementação se divide e como os módulos cooperam.

## Leitura por assunto

| Documento | Abrange |
|---|---|
| [Arquitetura e ciclo de vida](architecture.md) | Composição em `index.ts`, eventos de sessão e conexão dos módulos. |
| [Tool, estado e regras de transição](tool-and-state.md) | Ações da tool, validação, IDs, ordem estrita e estados permitidos. |
| [Snapshots e reconstrução da sessão](session-and-persistence.md) | Persistência no histórico, validação de dados e recuperação do branch atual. |
| [Widget e renderização](widget-and-rendering.md) | Janela de tarefas, apresentação dos resultados e resumo final. |
| [Detecção automática de erros](automatic-errors.md) | Evento de falha de ferramenta, transição para `error` e persistência. |

## Mapa do código

| Módulo | Responsabilidade |
|---|---|
| `index.ts` | Cria o estado compartilhado, registra a tool e o hook de erros, e reconstrói/atualiza o estado nos eventos de sessão. |
| `types.ts` | Tipos de tarefa, estado, ações e invariantes do domínio. |
| `state.ts` | Operações puras de criar, adicionar, atualizar, limpar e copiar snapshots do estado. |
| `tools.ts` | Schema e execução sequencial da tool `todo`, mensagens e apresentação do resultado. |
| `reconstruct.ts` | Normalização de snapshots e reconstrução do último estado válido no branch. |
| `errors.ts` | Conversão de falhas de outras tools em status `error` da tarefa ativa. |
| `widget.ts` | Widget acima do editor e seleção da janela visível. |
| `render.ts` | Cores, linhas, janela de itens e resumo de conclusão. |
| `tests/` | Testes unitários da lógica, da integração com a API de extensão e da UI. |

## Fluxo resumido

1. `index.ts` cria um holder de estado e registra os eventos `session_start` e `session_tree`.
2. A tool `todo` aplica operações de `state.ts` e inclui o snapshot atualizado no resultado da tool.
3. `reconstruct.ts` usa os resultados de `todo` e as entradas customizadas de erro para restaurar o estado do branch atual.
4. `widget.ts` e `render.ts` refletem o estado no widget e no histórico da conversa.
5. `errors.ts` observa falhas de execução de outras ferramentas e registra a transição automática da tarefa ativa para `error`.
