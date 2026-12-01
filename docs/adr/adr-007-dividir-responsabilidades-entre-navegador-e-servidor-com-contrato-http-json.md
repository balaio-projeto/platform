# ADR-007: Dividir o Origem entre navegador e servidor, com um contrato HTTP/JSON em /api/v1

- **Status:** Proposta
- **Data:** 2026-12-01
- **Autor:** Gabriel
- **Projeto:** Origem · marketplace da economia criativa e do artesanato de Pernambuco

## Contexto

A stack combinada com a disciplina de Desenvolvimento Web é Next.js 16 (App Router), React 19 e TypeScript no frontend, com um `api-gateway` e cinco serviços Spring Boot no backend, cada serviço com seu PostgreSQL. Os ADRs 001 a 006 decidem como partes do servidor se organizam por dentro, mas nenhum registra onde termina o cliente e começa o servidor.

No Next.js essa fronteira não é óbvia, porque o mesmo projeto tem código que roda no navegador e código que roda no servidor. Sem a divisão escrita, uma regra pode ir parar do lado errado, como um preço calculado no navegador e aceito pelo servidor, ou um token de sessão acessível ao JavaScript da página.

Este ADR registra a divisão que o código já pratica e a transforma em regra para o que for construído daqui em diante.

## Preocupações

Integridade de preço, estoque, papel e pagamento; confidencialidade da sessão e dos segredos; carregamento inicial das páginas; evolução do frontend e do backend sem quebra entre eles; prazo; custo de infraestrutura.

## Decisão

Adotar a divisão cliente-servidor abaixo. **O navegador cuida da interação e é tratado como não confiável. O servidor decide tudo o que envolve dinheiro, estoque, identidade, permissão e dados compartilhados.**

### O que roda no navegador

| Responsabilidade | Como é feito |
| --- | --- |
| Interação | Componentes React marcados com `'use client'`: sacola, favoritos, formulários, busca, vídeos, mapa e gráficos |
| Validação de formulário e cálculos de exibição | Servem para orientar quem usa. O servidor valida e calcula de novo |
| Dados guardados no aparelho | Sacola, favoritos, histórico de busca e vídeos curtidos ou salvos do visitante; tema e preferências de tela; rascunho de peça; compra pendente com sua chave de idempotência. O token de sessão não fica acessível ao JavaScript |
| Atualização de tela | Consulta periódica: notificações a cada 60 s e estado do pagamento a cada 8 s, por até 5 minutos. Não há WebSocket nem SSE |
| Uso sem internet | O service worker mostra uma página de aviso. Não guarda respostas da API |
| Serviços externos chamados direto | ViaCEP (endereço pelo CEP), Nominatim e OpenStreetMap (mapa de eventos) e VLibras (acessibilidade). Nenhum recebe o cookie de sessão. O pagamento acontece na página do Mercado Pago, por redirecionamento |

### O que roda no servidor

| Camada | Responsabilidade |
| --- | --- |
| Servidor do Next.js: páginas | Monta as páginas no servidor (nenhuma das 45 declara `'use client'`) e busca no gateway os dados iniciais |
| Servidor do Next.js: `src/proxy.ts` | Antes de abrir uma área protegida, confirma a sessão no backend e redireciona conforme o papel |
| Servidor do Next.js: Route Handler `/api/v1` | Recebe as chamadas do navegador e as encaminha ao gateway. Converte o cookie de sessão em `Authorization: Bearer`, filtra cabeçalhos, limita o tempo de espera e o tamanho dos envios de mídia e da comunidade. Não guarda regra de negócio nem acessa banco |
| `api-gateway` | Ponto de entrada dos serviços: valida o JWT, a origem e o papel de cada rota e encaminha ao serviço dono |
| Serviços de perfil, catálogo, commerce, community e events | Validam o JWT de novo, aplicam as regras de negócio, gravam nos próprios bancos e guardam os segredos das integrações |

### Contrato entre os dois

| Item | Regra |
| --- | --- |
| Endereço | O navegador chama somente `/api/v1` na mesma origem do Next.js. O servidor do Next.js chama o gateway por `API_GATEWAY_URL`. As telas usam os módulos de `src/services/api/` |
| Formato | JSON. Arquivos (fotos, vídeos e capas) trafegam como arquivo |
| Resposta | `{ "dados": ..., "erro": null }`, com `paginacao` nas listas paginadas. Exclusões podem responder 204 sem corpo |
| Erro | `{ "dados": null, "erro": { "codigo", "mensagem" } }`, com detalhe de campo quando houver. O frontend decide pelo status e pelo `codigo`, nunca pelo texto da mensagem |
| Status | 400 dados inválidos; 401 sem sessão; 403 sem permissão; 404 não encontrado; 409 conflito; 413 corpo acima do limite; 429 excesso de tentativas, com `Retry-After`; 502 gateway fora do ar; 503 serviço fora do ar |
| Sessão | Cookie `balaio_sessao`, HttpOnly, SameSite=Lax e Secure em HTTPS, com um JWT RS256 de até 60 minutos. O token não vem no JSON |
| Escrita autenticada por cookie | Exige `Origin` autorizada |
| Repetição segura | Checkout e envio de mensagem do pedido levam `Idempotency-Key` |
| Dados do checkout | O navegador envia peças, quantidades, opção de frete, endereço, cupom e observações. Não envia preço: o commerce cota as peças no catálogo e calcula frete, desconto e total |
| Pagamento | O estado do pagamento vem do backend. Parâmetros na URL de retorno não alteram o pedido |
| Versão | Prefixo `/api/v1`. Acrescentar um campo é compatível. Remover um campo ou mudar seu significado exige ajustar o frontend na mesma entrega ou publicar um novo prefixo |
| Documentação | Rotas e esquemas em `api-gateway/docs/openapi.yaml`; acesso por rota em `api-gateway/docs/matriz-rotas.csv`; guia de uso em `Balaio-Front/Frontend/docs/api.md`. Rota nova ou alterada atualiza esses arquivos na mesma entrega |

## Justificativa

Montar as páginas no servidor entrega o conteúdo já no HTML e permite conferir a sessão antes de mostrar uma área protegida. A interação fica no navegador porque sacola, formulários e vídeos precisam responder sem recarregar a página.

Com uma única origem para o navegador, o cookie de sessão pode ser HttpOnly, o navegador não precisa conhecer o endereço do gateway nem depender de CORS, e o servidor do Next.js usa o mesmo contrato para montar as páginas.

As verificações que protegem o negócio ficam no gateway e nos serviços, e não só no Next.js, porque em produção o gateway também tem endereço público e pode ser chamado sem passar pelo frontend. As regras de rota no frontend existem para a navegação; quem autoriza é o backend.

## Consequências

**O que a gente ganha**

- Fica definido onde cada regra nova deve ser escrita.
- Alterar o navegador não muda preço, papel nem estado do pagamento.
- O backend pode mudar por dentro sem afetar o frontend, desde que o contrato se mantenha.

**O que a gente perde**

- Cada chamada do navegador passa pelo Next.js e pelo gateway antes de chegar ao serviço, um salto a mais.
- Se o servidor do Next.js cair, o site para, mesmo com o backend no ar.
- O Route Handler e o `src/proxy.ts` têm regras por rota, que precisam de manutenção quando surgem rotas novas.
- As regras de acesso aparecem no frontend e no gateway, e podem divergir.
- O contrato não é gerado automaticamente: os tipos TypeScript e o `openapi.yaml` são mantidos à mão e podem ficar atrás do código.
- A consulta periódica atrasa avisos em até um minuto e gera chamadas mesmo sem novidade.
- O CEP e o endereço de eventos são enviados a serviços de terceiros, e a falha deles afeta essas telas.
- O VLibras é um script de terceiro que roda dentro da página. Ele não lê o cookie de sessão, mas tem acesso ao conteúdo exibido.

## Alternativas consideradas

- **Aplicação só no navegador (SPA) chamando o gateway direto.** Dispensaria o salto pelo Next.js, mas exigiria CORS e sessão entre origens diferentes, ou o token acessível ao JavaScript, além de entregar a página sem conteúdo no primeiro carregamento.
- **Tudo montado e gravado no servidor, com formulários ou Server Actions.** Reduziria o código no navegador, mas sacola, favoritos, vídeos e acompanhamento do pagamento precisam de interação, e as escritas passariam a ter um segundo caminho além de `/api/v1`.
- **Next.js como backend, com as regras de negócio e o acesso ao banco.** Teria menos aplicações para manter, mas duplicaria ou substituiria os serviços Spring Boot e quebraria a separação de dados por serviço.

## Rastreabilidade

**Atributo de qualidade:** Segurança · Integridade

**Cenário que originou a decisão:**

> Em ambiente de integração, com frontend, gateway e serviços no ar, um comprador autenticado altera as requisições feitas pelo navegador: acrescenta preço e total ao checkout, chama rotas de artesão e de administrador e tenta ler o token de sessão por JavaScript. Também é enviada uma escrita com o cookie de sessão a partir de uma origem não autorizada. O sistema calcula o pedido com o preço do catálogo, ignorando ou recusando o valor enviado; responde 403 às rotas fora do papel e à origem não autorizada; e não expõe o token em `document.cookie`, no armazenamento do navegador nem no corpo das respostas. O cenário passa com zero requisições adulteradas aceitas.

**Padrão arquitetural adotado:** Cliente-servidor, com o servidor do Next.js como intermediário do navegador (Backend for Frontend) e um API Gateway na entrada dos serviços

**Táticas empacotadas:** Autenticar atores; Autorizar atores; Limitar o acesso; Validar a entrada

**Código:**

- `Balaio-Front/Frontend`: `src/app/`, `src/proxy.ts`, `src/app/api/v1/[...caminho]/route.ts`, `src/services/api/` (`cliente.ts`, `proxy.ts`, `gateway.ts`, `rotas-proxy.ts`) e `src/services/sessao/`.
- `api-gateway`: `GatewayAccessPolicy`, `GatewayAuthenticationFilter` e `GatewayCorsFilter`.
- `profile-service`: `CookieSessaoAdapter`.
- `commerce-service`: `PedidosController` e `PedidoService`.

## Verificação

**O que já existe**, executado em 2026-12-01 na branch `develop`:

- `npm run test:auth` no frontend: 15 testes aprovados, entre eles cookie HttpOnly, exigência de `Origin` nas escritas, recusa de caminhos ambíguos e 502 com o gateway fora do ar.
- `npm run test:session` no frontend: 22 testes aprovados, entre eles áreas por papel, envio da sessão como Bearer e preservação do envelope do gateway.
- `GatewayRouteMatrixTests` no `api-gateway` (JDK 25): 6 testes aprovados, que conferem a consistência entre as rotas configuradas, a política de acesso e a matriz de rotas.
- `OpenApiCoverageTests` no `api-gateway` (JDK 25): 2 testes aprovados, que falham quando um caminho roteado ou uma operação da matriz de rotas não está no `openapi.yaml`.

**O que falta**

- **Teste do cenário completo:** numa pilha descartável, entrar como comprador; enviar um checkout com `preco` e `total` forjados e conferir que o pedido saiu com o preço do catálogo ou foi recusado; chamar uma rota de artesão e uma de administrador esperando 403; repetir uma escrita com `Origin` não autorizada esperando 403; e conferir que o token não aparece em `document.cookie`, no armazenamento do navegador nem nas respostas.
- **Conteúdo do contrato:** o teste de cobertura confere apenas caminhos e métodos. Parâmetros, esquemas e respostas do `openapi.yaml` são mantidos à mão, e nenhum teste os compara com os serviços.
