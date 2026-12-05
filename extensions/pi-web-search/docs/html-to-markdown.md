# Conversão de HTML para Markdown

O módulo `html-to-markdown/` transforma o HTML já obtido pelo coletor em Markdown. Ele não faz requisições HTTP nem executa JavaScript; páginas que dependem de JavaScript são tratadas pelo renderer opcional antes de chamar o conversor.

## Pipeline

1. Analisa o HTML com Cheerio.
2. Remove elementos que normalmente são ruído ou conteúdo executável, incluindo `script`, `style`, `noscript`, `svg`, `iframe`, navegação, cabeçalho, rodapé e roles equivalentes.
3. Remove comentários, doctype, elementos ocultos e nós vazios.
4. Escolhe a raiz de conteúdo na ordem `article` → `main` → `[role="main"]` → `body`; se não houver candidato, converte o documento disponível.
5. Remove atributos que não pertencem à whitelist. A classe `language-*` em `<code>` é preservada para identificar blocos de código.
6. Renderiza e normaliza Markdown. Links e referências relativas usam a URL-base informada pelo coletor.

## Contrato de saída

O conversor evita HTML bruto na saída e filtra protocolos de URL fora da whitelist definida pelo módulo. Atributos e elementos são sanitizados antes da renderização; quando a URL não pode ser mantida, o destino é removido ou tratado como texto conforme o tipo de elemento.

O resultado é uma representação legível do conteúdo principal, não uma cópia fiel do DOM nem de toda a página. Sites com marcação incomum podem exigir leitura cuidadosa do Markdown produzido. Consulte também [Coleta e renderer](fetch-and-renderer.md) para o fluxo anterior à conversão.
