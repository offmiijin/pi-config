# Worktrees e workspace Git

`worktree.ts` administra o workspace de cada sessão. `session.ts` define os caminhos que as tools devem usar: `originalCwd` identifica o diretório aberto inicialmente; `workspaceCwd` é a raiz efetiva usada pelas tools.

## Escolha do workspace

A opção `worktree.mode` aceita:

- **`worktree`** (padrão): para repositório Git limpo, cria um worktree em `worktree.root` (padrão `/tmp/pi-worktrees`) e uma branch local `sandbox/<id>` a partir do `HEAD` atual. O sandbox monta esse worktree; a raiz original do projeto não é montada como workspace. `gitDir` é montado seletivamente para operações Git.
- **`in-place`**: usa a raiz Git original como workspace. Mantém bubblewrap, capabilities, Seccomp, Landlock e filtros de arquivos, mas alterações e commits afetam diretamente a branch checkoutada. Preview/promoção para a raiz original não se aplica.

Um diretório sem Git usa a própria raiz aberta, sem operações Git ou limpeza de worktree.

No modo `worktree`, a criação recusa alterações locais (incluindo arquivos não rastreados) para evitar misturar trabalho preexistente. Também recusa criar o worktree dentro de sua própria área gerenciada, o que impediria isolamento correto. A configuração `worktree.enabled: false` com repositório Git e modo `worktree` bloqueia a inicialização em vez de usar a raiz original silenciosamente.

## Branches persistidas e recuperação

A branch de trabalho ativa, quando não é a branch temporária criada automaticamente, é persistida como entrada da sessão do pi. Ao retomar uma sessão, o sandbox tenta anexar um worktree novo àquela branch local. Se ela estiver em uso em outro worktree, a inicialização é bloqueada; não há checkout forçado. Se foi apagada, a sessão cria uma nova branch temporária baseada na branch original atual e mostra um aviso.

Cada worktree gerenciado inclui metadados com a identidade, caminhos, branch e PID. Um lease é atualizado a cada 10 segundos; um lease com mais de 60 segundos pode ser considerado expirado, mas a limpeza também verifica o estado do processo e evita remover o worktree ativo. Worktrees órfãos são limpos ao iniciar sessões posteriores. O caminho de limpeza é validado contra a raiz gerenciada antes de remoção.

## Cleanup

Com `worktree.cleanup: always`, o encerramento restaura um preview pendente, remove o worktree temporário e remove somente a branch temporária `sandbox/<id>` criada pelo sandbox. Branches nomeadas de trabalho permanecem no repositório. `cleanup: never` deixa os recursos da sessão no disco.

Em `in-place` e em projetos sem Git não há worktree temporário a remover. `/tmp` pode ser efêmero no host/ambiente de execução; use uma raiz persistente configurada se for necessário reter worktrees entre execuções.

## Preview e restore

`/promote-preview` ou `sandbox_promote_preview` copia alterações rastreadas e arquivos novos selecionados do worktree para a raiz original, sem substituir a branch do projeto. Pode receber `files` para limitar a seleção. O snapshot dos arquivos originais é mantido em memória para restauração.

`/promote-restore` ou `sandbox_promote_restore` restaura esse snapshot. Tanto restore como novas promoções recusam sobrescrever arquivos que tenham sido alterados externamente desde a promoção. A promoção valida paths relativos e paths reais para impedir escapes por traversal ou symlink.

Preview é um recurso temporário de live preview, não equivale a commit/merge e não existe no modo `in-place`. Consulte [Configuração](configuration.md) para os caminhos e [Arquitetura](architecture.md) para o ciclo de sessão.
