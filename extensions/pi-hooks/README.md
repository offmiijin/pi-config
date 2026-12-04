# pi-hooks

Hooks para chamadas da tool `bash` do Pi. A extensão registra três verificações independentes: bloqueio de commits em branches protegidas, bloqueio condicional de force push e um guarda por padrões para comandos de risco específico.

## Hooks

### `block-protected-commit.ts`

Bloqueia `git commit` em `main`, `master` e `development`, sem depender de skill ativa e sem exceção por flags ou confirmação do usuário. Reconhece comandos em cadeias simples e opções globais do Git; considera o diretório de `git -C <path>` quando informado. A recomendação é criar e usar uma branch de trabalho.

### `block-force-push.ts`

Quando a skill `git-commit` está ativa, bloqueia force push (`--force`, `--force-with-lease` e formas compatíveis) direcionado a `main` ou `master`; também cobre `--all` e `--mirror` em um push forçado. A detecção da skill aceita seu nome/caminho (`git-commit` ou `git_commit`), não qualquer arquivo `SKILL.md`. Não é um bloqueio geral de todo push forçado.

### `security-guard.ts`

Reconhece padrões específicos no comando, incluindo fork bombs, download remoto canalizado diretamente para um shell, process substitution com `curl`/`wget` e `eval` com entrada dinâmica. O comportamento é controlado por `PI_SECURITY_MODE`:

| Modo | Comportamento para padrões reconhecidos |
|---|---|
| `interactive` (padrão) | Com UI, pede para permitir uma vez ou bloquear; sem UI, bloqueia. |
| `strict` | Bloqueia automaticamente. |
| `permissive` | Permite; com UI, mostra um aviso. |
| `audit-only` | Permite; com UI, mostra um aviso. |

Valores desconhecidos retornam a `interactive`. Nos modos `permissive` e `audit-only`, sem UI, o comando é permitido sem notificação.

## Limites e relação com `pi-sandbox`

Os hooks inspecionam padrões reconhecíveis no texto dos comandos; não são um parser completo de shell nem uma barreira geral contra todas as formas equivalentes de execução. `security-guard` cobre casos específicos que complementam o isolamento do `pi-sandbox`, mas não o substitui. A proteção de commits em branches protegidas é independente dessa análise de padrões.

## Testes

Na raiz do repositório:

```bash
npm run test:pi-hooks
```
