# pi-agent-type

Alterna o modo de trabalho do agente entre `coder`, `planner` e `writer` com o comando `/agent`. Cada modo acrescenta suas diretrizes ao system prompt e pode ajustar as tools ativas ou restringir edição de arquivos.

## Uso

```text
/agent          # abre o menu de seleção no TUI
/agent coder
/agent planner
/agent writer
```

A troca persiste como entrada `agent-switcher` na sessão do Pi. O modo é restaurado ao iniciar ou retomar a sessão. A extensão também emite `custom:agent-switch`, usado pelo `pi-status-bar` para atualizar o badge.

## Modos

| Modo | Foco | Tools e arquivos |
|---|---|---|
| `coder` | Desenvolvimento de código, com diretrizes de simplicidade, planejamento e mudanças cirúrgicas. | Mantém as tools padrão disponíveis, incluindo leitura, edição, escrita e bash. |
| `planner` | Planejamento, arquitetura e análise antes da implementação. | Pode ler arquivos de qualquer tipo; `edit` e `write` são limitados a `.md`; `bash` é bloqueado para não contornar essa restrição. |
| `writer` | Criação, revisão e refinamento de texto. | Pode ler arquivos de qualquer tipo; `edit` e `write` são limitados a `.md`; `bash` é bloqueado para não contornar essa restrição. |

As restrições Markdown valem para as tools built-in `edit` e `write`; tools de outras extensões não são removidas nem recebem essa restrição automaticamente. O modo `coder` não aplica a política de extensão de arquivo.

## Como funciona

Ao mudar de modo, a extensão ajusta as tools gerenciadas, grava o estado na sessão e notifica listeners. No início de cada sessão, recupera a última entrada válida. Antes de cada resposta, acrescenta ao system prompt as diretrizes correspondentes ao modo atual.

Em `planner` e `writer`, além de validar os caminhos recebidos por `edit`/`write`, bloqueia `bash`, pois redirecionamentos e comandos shell poderiam modificar arquivos fora da política Markdown.

## Testes

Na raiz do repositório:

```bash
npm run test:pi-agent-type
```
