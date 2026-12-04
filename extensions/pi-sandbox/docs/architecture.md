# Arquitetura e ciclo de sessão

`index.ts` é o ponto de composição da extensão. A separação principal é entre a orquestração do ciclo de vida, a construção do sandbox e os adaptadores das tools.

## Inicialização

No evento `session_start`, a extensão:

1. Registra o diretório inicial e consulta `ctx.isProjectTrusted()`.
2. Se `--no-sandbox` foi passado, habilita o opt-out explícito e retorna. Caso contrário, carrega defaults, configuração global e — somente para projeto confiável — configuração local.
3. Se a configuração efetiva tiver `enabled: false`, também trata como opt-out explícito. Se `bwrap` estiver ausente, mantém o sandbox inativo e bloqueia as tools em vez de executá-las no host.
4. Emite avisos de pré-requisitos (ripgrep e user namespaces), cria/seleciona o workspace Git e resolve os diretórios de cache e quarentena.
5. Resolve o filtro Seccomp e o helper Landlock. Um filtro Seccomp ausente desativa essa camada com aviso; Landlock é obrigatório por padrão e a ausência do helper ou ABI insuficiente aborta a inicialização quando `landlock.required` está ativo.
6. Só depois de concluir as validações marca a sessão como ativa e cria os diretórios de quarentena.

Falhas inesperadas durante o bootstrap limpam a sessão e deixam as tools bloqueadas. O wrapper `sandboxTool` mantém schema e descrição da tool original do pi e substitui apenas as operações por implementações sandboxed.

## Camadas

| Camada | Módulo | Papel |
|---|---|---|
| Namespaces e mounts | `bwrap-executor.ts` | Isola filesystem, rede, `/tmp`, `/run`, HOME e ambiente do processo. |
| Linux capabilities | `bwrap-executor.ts` | Aplica cada item de `capabilities.drop` via `--cap-drop`. |
| Seccomp BPF | `bwrap-executor.ts`, `gen-seccomp/src/main.rs` | Aplica o filtro default-allow, bloqueando as syscalls listadas no BPF. |
| Landlock | `bwrap-executor.ts`, `gen-seccomp/src/landlock_exec.rs` | Acrescenta uma allowlist de acesso ao filesystem dentro do namespace. |
| Arquivos negados | `bwrap-executor.ts` | No perfil normal, mascara os arquivos que correspondem a `denyFilePatterns` com `/dev/null`. |

São camadas de defesa em profundidade, não uma máquina virtual: o processo continua usando o kernel Linux do host e o mesmo usuário. O perfil normal monta o workspace como read-write; mounts adicionais configurados também alteram a superfície exposta.

## Perfis e ferramentas

- **`normal`**: usado pelas tools comuns do pi, incluindo `read`, `write`, `edit`, `bash`, `find`, `ls`, `grep` e `verify`. O workspace está disponível para o trabalho de desenvolvimento.
- **`fetch`**: usado por `sandbox_fetch`; grava na área de downloads, não monta o workspace e pode ter rede conforme os controles do perfil.
- **`quarantine`**: usado por `sandbox_quarantine_exec`; não monta o workspace e não compartilha rede. Monta somente diretório de execução e caches configurados.

`sandbox_install_dependencies` é uma exceção controlada: exige sandbox ativo e projeto confiável, usa um comando gerado a partir do manifesto detectado e executa no workspace normal. `sandbox_promote` copia um artefato específico de volta ao workspace; previews Git são tratados separadamente por `worktree.ts`.

## Encerramento e opt-out

No `session_shutdown`, a extensão atualiza a branch da sessão, persiste sua identidade quando aplicável, emite o evento de encerramento, aplica a política de cleanup e restaura o diretório local da sessão.

Há três resultados distintos para a ativação:

- **Ativa**: tools normais usam `bwrap` e o workspace selecionado.
- **Falha/indisponível**: tools normais retornam erro de bloqueio; não há fallback silencioso.
- **Opt-out explícito** (`--no-sandbox` ou `enabled: false`): tools built-in voltam ao comportamento normal do pi no host. Tools de quarentena continuam exigindo isolamento e são recusadas.

## Mapa dos módulos

Veja [Documentação dos módulos](README.md) para a lista completa e [Executor](executor.md), [Configuração](configuration.md), [Worktrees](worktrees.md) e [Quarentena](quarantine.md) para os detalhes de cada limite.
