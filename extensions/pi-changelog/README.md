# pi-changelog

Registra o comando `/pi-changelog` para mostrar um arquivo `CHANGELOG.md` como entrada Markdown colorida no chat, usando o tema atual do Pi. O conteúdo é acrescentado visualmente ao histórico e não é enviado ao modelo como uma nova mensagem.

## Arquivo exibido

Por padrão, lê:

```text
~/.pi/agent/CHANGELOG.md
```

A extensão não consulta releases remotos nem descobre automaticamente a versão do pacote: ela lê o arquivo configurado e exibe seu conteúdo.

Para usar outro arquivo, crie `config.json` no diretório da extensão:

```json
{
  "changelogPath": "~/.pi/agent/CHANGELOG.md"
}
```

`changelogPath` aceita `~` e caminhos absolutos. Caminhos relativos são resolvidos a partir do diretório da extensão. Se `config.json` estiver ausente, o caminho padrão é usado; se o JSON ou o valor de `changelogPath` forem inválidos, a extensão avisa e volta ao padrão.

Se o arquivo não existir ou não puder ser lido, o comando mostra uma notificação com o problema. Um changelog vazio produz uma notificação informativa. O componente visual usa o renderer Markdown do `pi-tui`, sem um widget TUI customizado.

## Testes

Na raiz do repositório:

```bash
npm run test:pi-changelog
```
