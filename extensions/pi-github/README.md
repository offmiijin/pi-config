# pi-github

Extensão do Pi para consultar e gerenciar issues e pull requests do GitHub usando a CLI oficial `gh`. O agente pode chamar tools para operações pontuais; o comando `/github` oferece fluxos interativos no Pi.

## Pré-requisitos e autenticação

- A CLI `gh` instalada e disponível no `PATH`.
- Uma sessão autenticada, configurada por `gh auth login` ou pela variável `GH_TOKEN`.
- A extensão carregada pelo Pi.

Durante a carga da extensão, `auth.ts` verifica `gh --version` e `gh auth status` (timeout de 8 segundos por chamada). No início da sessão, o Pi exibe um aviso se a CLI estiver ausente ou não autenticada. Sem `gh`, as tools e `/github` não são registrados; com `gh` instalado, mas sem autenticação, eles continuam disponíveis e as operações podem falhar.

As operações usam a API `gh` configurada no ambiente e, por padrão, o repositório atual. Algumas tools de busca, visualização e edição aceitam `repo: "owner/name"` para selecionar outro repositório.

## Tools

| Tool | Função e parâmetros principais |
|---|---|
| `github_create_pr` | Cria PR com título Conventional Commits, `head`, `body` e opções `base` (padrão `main`) e `draft`. |
| `github_create_issue` | Cria issue com título Conventional Commits, `body`, `labels` e `assignees`. A tool exige ao menos uma label. |
| `github_search` | Busca issues e PRs pela sintaxe nativa do GitHub; aceita `query`, `repo` e `state` (`open`, `closed`, `all`). |
| `github_list_prs` | Lista PRs por `state` (`open`, `closed`, `merged`, `all`), `author` e `limit`. |
| `github_list_issues` | Lista issues por `state` (`open`, `closed`, `all`), `labels` e `limit`. |
| `github_pr_view` / `github_issue_view` | Exibe descrição, estado, autor, labels, assignees e até cinco comentários recentes; a visualização de PR também mostra branches e mergeabilidade. |
| `github_edit_pr` | Edita título, body, branch base, labels, assignees e milestone. |
| `github_edit_issue` | Edita título, body, estado (`open`/`closed`), labels, assignees e milestone. |

As listagens aceitam limites de 1 a 100 (padrão 10); números de issue/PR devem ser inteiros positivos. `repo`, quando disponível, segue `owner/name`. As ferramentas de criação e listagem atuam no repositório atual.

Em edição, `labels` e `assignees` representam a **lista final desejada**: a extensão compara com o estado atual e calcula o que adicionar/remover. Uma lista vazia limpa todos os itens correspondentes. Chamadas sem nenhum campo para alterar são rejeitadas.

## Comando `/github`

```text
/github                         # ajuda
/github pr create|list|view|edit
/github issue create|list|view|edit
/github search <query>
/github auth
```

- `pr create` e `issue create` perguntam os campos do título e abrem o editor para o body. A criação de PR também pede branches de origem/base e opção de draft; a de issue permite informar labels.
- `pr list` e `issue list` (também `ls`) mostram até 20 itens abertos do repositório atual. Com UI, permitem selecionar um item; sem UI, mostram a lista.
- `pr view <número>` e `issue view <número>` exibem detalhes e até três comentários recentes.
- `pr edit <número>` e `issue edit <número>` pedem os campos a alterar; entradas vazias mantêm os valores existentes. Edição interativa de PR não altera o estado.
- `search <query>` faz uma busca; sem query, o comando pergunta o texto na UI.
- `auth` verifica a autenticação e mostra o usuário detectado; `help` ou nenhum subcomando mostra esta lista.

Os fluxos interativos atuam no repositório atual e não expõem o parâmetro `repo` das tools. Em contraste com as tools, deixar labels ou assignees em branco ao editar pelo comando significa mantê-los; as tools aceitam listas vazias para removê-los. A criação interativa de issue permite labels vazias, embora a tool `github_create_issue` exija ao menos uma.

## Títulos Conventional Commits

As operações de criação montam e validam o título no formato:

```text
<tipo>(<escopo>)[!]: <descrição> [#<tarefa>]
```

Exemplos: `feat(auth): Adiciona login com JWT` e `fix(api/orders): Corrige validação de cupom #123`.

Tipos aceitos: `feat`, `fix`, `refactor`, `docs`, `style`, `test`, `chore`, `ci`, `build`, `perf` e `revert`. Escopo é obrigatório e aceita letras, números, `_`, `-`, `.`, `/`; o identificador da tarefa é opcional. `breaking: true` inclui `!` após o escopo. A descrição das tools pede `BREAKING CHANGE: <descrição>` no body para breaking changes, mas a validação implementada confere o formato do título, não o conteúdo do body. As tools de edição recebem o título diretamente e não aplicam essa validação.

## Execução e tratamento de erros

`index.ts` registra as tools e `/github` quando `gh` está instalado. Os módulos chamam a API de `gh.ts`, que monta os argumentos da CLI e executa por `pi.exec()` (timeout padrão de 30 segundos). Falhas de execução, timeout e respostas JSON inválidas são convertidas em erros das operações.

## Testes

Na raiz do repositório:

```bash
npm run test:github
```

O script executa Vitest em `extensions/pi-github`. Os testes usam mocks para a CLI e cobrem autenticação, construção dos comandos `gh`, tools e validação de títulos; não exigem uma conta GitHub real.

## Código

- `index.ts`: ciclo de vida e registro de tools/comando.
- `auth.ts`: diagnóstico inicial e orientação de instalação da CLI.
- `gh.ts`: wrapper de execução do `gh` via `pi.exec()`.
- `types.ts`: schemas dos parâmetros e formatos de resposta.
- `tools/`: operações do agente; `tools/validate.ts` constrói/valida títulos.
- `commands/github.ts`: fluxos interativos de `/github`.
- `tests/`: testes de autenticação, wrapper, tools e validação.
