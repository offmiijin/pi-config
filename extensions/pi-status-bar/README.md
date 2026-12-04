# pi-status-bar

Adiciona um editor customizado e um footer ao TUI do Pi. A extensão não registra comandos próprios e não faz nada quando a sessão não tem UI.

## O que aparece

**Editor**

- Versão do Pi, resolvida pelo `package.json` ao lado do executável ou, como fallback, por `pi --version`.
- Total de memórias informado pelo evento `custom:memory-stats` do `pi-memory`.
- Modelo e provedor atuais, nível de thinking e badge do agente (`CODER`, `PLANNER` ou `WRITER`).
- Uso de contexto em relação à janela do modelo, tokens de entrada/saída da última resposta, tokens acumulados na sessão e custo acumulado.

**Footer**

- Nome da pasta do projeto e branch Git.
- Quando o `pi-sandbox` informa uma sessão, mostra a branch do workspace e indica se o modo é `in-place` ou se há uma branch-base isolada.

O layout é responsivo ao tamanho do terminal e usa as cores do tema ativo do Pi. Valores ausentes ou payloads inválidos de sessão/eventos caem para defaults, sem impedir o registro dos componentes.

## Integração e ciclo de vida

`index.ts` registra o componente de `status-bar.ts`. Em `session_start`, se a UI estiver ativa, a extensão instala o editor e o footer. Atualiza modelo, thinking, contexto e uso de tokens/custo ao receber eventos do Pi; acompanha também os eventos customizados de `pi-agent-type`, `pi-memory` e `pi-sandbox` quando essas extensões estão presentes.

O total de tokens e o custo começam pela soma do uso das mensagens do assistente já existentes na sessão e são atualizados a cada resposta. O badge do agente é restaurado da última entrada `agent-switcher` da sessão, além de reagir a mudanças durante a execução.

## Testes

Na raiz do repositório:

```bash
npm run test:pi-status-bar
```
