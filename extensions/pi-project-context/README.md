# pi-project-context

Detecta o contexto operacional do workspace sem executar comandos ou alterar `AGENTS.md`. O resultado é informação auxiliar para o agente, não instrução fornecida pelo usuário.

## O que detecta

- Stack por arquivos de manifesto e marcadores no diretório do workspace. Inclui, entre outras, Node.js/TypeScript, Deno, Python, Go, Rust, Java/Kotlin, PHP, Ruby, Elixir, Swift, Dart/Flutter, C/C++, Scala, Zig, Haskell e C#.
- Frameworks e dependências conhecidas em `package.json`, arquivos `requirements*.txt`, `pyproject.toml`, `Cargo.toml`, `go.mod`, `composer.json`, `Gemfile` e `mix.exs` (por exemplo React, Next.js, Vitest, Django, FastAPI, Tokio, Gin, Laravel, Rails e Phoenix).
- Versões quando há um marcador simples e confiável: Node pela propriedade `engines.node`, Python por `.python-version` e Go pela diretiva `go` em `go.mod`.
- Package manager pelo campo `packageManager` ou lockfile (`pnpm`, `yarn`, `bun` e `npm`). Se houver `package.json` sem declaração/lockfile conhecido, usa `npm`.
- Scripts padrão `test`, `typecheck`, `lint` e `build` declarados em `package.json`; não infere comandos que não existam.

A detecção é baseada em arquivos no diretório de trabalho atual. Não instala dependências, não executa scripts e não faz uma análise recursiva de subdiretórios.

## Persistência e injeção no prompt

O snapshot derivado é gravado em `.pi/project-context.json`, com versão do formato, horário de detecção, stack, package manager e comandos com sua origem. A gravação é atômica; o diretório `.pi` recebe permissão `0700` e o arquivo `0600`.

Um resumo compacto é acrescentado ao system prompt antes de cada resposta. A extensão atualiza o contexto no início da sessão e ao navegar pela árvore da sessão (`session_tree`). Se o `pi-sandbox` anunciar um workspace efetivo, a detecção e o cache usam esse workspace; no encerramento do sandbox, volta ao diretório normal.

O arquivo pode ser consumido por outras ferramentas, como `verify` do `pi-sandbox`. Esse consumidor verifica a atualidade do snapshot em relação ao `package.json` antes de reutilizar os comandos.

## Testes

Na raiz do repositório:

```bash
npm run test:pi-project-context
```
