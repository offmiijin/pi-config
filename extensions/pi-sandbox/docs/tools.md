# Tools e adaptadores

`index.ts` registra as tools da extensão. Para preservar a interface conhecida pelo pi, as tools built-in mantêm os schemas SDK e substituem suas operações de filesystem/processo por adaptadores que chamam bubblewrap.

## Tools built-in

| Tool | Módulo | Implementação sandboxed |
|---|---|---|
| `read` | `tools/read-ops.ts` | `cat` via `execInSandbox`; retorna stdout binário como Buffer e testa acesso ao arquivo. |
| `write` | `tools/write-ops.ts` | Cria diretórios e escreve o conteúdo por stdin, sem inserir conteúdo em argumentos do shell. |
| `edit` | `tools/edit-ops.ts` | Compõe leitura e escrita sandboxed; o SDK aplica a edição entre as duas operações. |
| `find` | `tools/find-ops.ts` | Usa `test` e `find`; o glob ignora `.git` e `node_modules` e limita resultados. |
| `ls` | `tools/ls-ops.ts` | Obtém metadados com `stat` e nomes de entrada com `find`. |
| `grep` | `tools/grep.ts` | Executa ripgrep com argumentos separados, reconstrói saída NDJSON e limita matches/bytes. |
| `bash` | `tools/bash-ops.ts` | Executa `bash -lc` dentro do perfil normal, com streaming e cancelamento. |
| `verify` | `tools/verify.ts` | Descobre e executa apenas as categorias de verificação suportadas. |

`user_bash` também encaminha `!comando` e `!!comando` para o executor normal quando o sandbox está ativo. No opt-out explícito, a extensão deixa o processamento padrão do pi ocorrer. Se o sandbox falhou, o comando é bloqueado.

## Proteções específicas do bash

`isBlockedInstall` recusa no bash normal comandos conhecidos de instalação/execução de pacotes externos e padrões comuns de download direto para shell. Isso não é um parser completo de shell: é uma barreira explícita para comandos detectados; prefira as tools dedicadas em vez de tentar contorná-la.

`bash-output.ts` compacta somente respostas JSON válidas e saídas longas de comandos de teste/log reconhecidos. Texto de comandos desconhecidos permanece intacto. A compactação não altera os arquivos ou patches produzidos.

## Verificação do projeto

`verify` aceita `test`, `typecheck`, `lint` e `build`, opcionalmente selecionados, e timeout entre 1 e 900 segundos. A descoberta considera primeiro comandos recentes e válidos de `.pi/project-context.json`, depois scripts equivalentes em `package.json`. O gerenciador é inferido de lockfiles. As verificações disponíveis rodam em sequência; falha individual é reportada e não interrompe as seguintes. Categorias ausentes são marcadas como indisponíveis.

Os comandos descobertos continuam sendo executados por `bash` dentro do perfil normal e não são comandos arbitrários fornecidos como parâmetro separado à tool.

## Tools de dependências e quarentena

| Tool | Módulo principal | Papel |
|---|---|---|
| `sandbox_install_dependencies` | `dependency-install.ts` + `index.ts` | Exige sandbox ativo e projeto confiável; escolhe um comando fechado pelo manifesto (npm, Go, Cargo ou Python) e instala no workspace atual. |
| `sandbox_fetch` | `quarantine.ts` | Baixa conteúdo HTTP(S) sem montar o workspace. |
| `sandbox_quarantine_exec` | `quarantine.ts`, `dependency-bootstrap.ts` | Executa um shell em área isolada, sem rede e sem workspace. |
| `sandbox_promote` | `quarantine.ts` | Copia um artefato escolhido de `runs` para um path do workspace. |
| `sandbox_promote_preview` / `sandbox_promote_restore` | `worktree.ts` | Aplica ou restaura preview de alterações Git; não se aplica ao modo `in-place`. |

Os detalhes dos perfis, diretórios e validações estão em [Quarentena](quarantine.md) e [Worktrees](worktrees.md).
