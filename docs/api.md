# API do Balaio

O frontend e qualquer cliente falam apenas com o `api-gateway` (`/api/v1/**`). A lista completa e os esquemas estão em [`api-gateway/docs/openapi.yaml`](https://github.com/balaio-projeto/api-gateway/blob/develop/docs/openapi.yaml). Cada serviço também expõe o seu `/v3/api-docs` na rede interna.

**Swagger UI:** a mesma especificação pode ser navegada e testada em `/docs`, sem login: https://balaio.torreszx.space/docs no site publicado (depois do deploy desta versão) e http://localhost:8080/docs no gateway local. Os exemplos de requisição e resposta estão no Swagger em cadastro, login, listagem de peças, sacola e checkout.

## Autenticação

1. `POST /api/v1/auth/cadastro` cria a conta (comprador ou artesão).
2. `POST /api/v1/auth/login` devolve a sessão em cookie. O JWT é RS256, emitido pelo `profile-service`.
3. As rotas `AUTHENTICATED`, `ARTESAO` e `ADMIN` exigem a sessão e o papel correspondente; sem ela, o gateway responde 401 ou 403.
4. `POST /api/v1/auth/logout` encerra a sessão.

Níveis de acesso: `PUBLIC` (sem login), `AUTHENTICATED` (qualquer conta), `ARTESAO` (dono do ateliê) e `ADMIN`.

## Exemplo

```http
GET /api/v1/pecas?size=1 HTTP/1.1
Host: balaio.torreszx.space
```

## Rotas por serviço

Gerado de `api-gateway/docs/matriz-rotas.csv`. Atualize a matriz e regenere esta lista quando incluir uma rota.

### catalog-service (12)

| Método | Caminho | Acesso | Tela |
|---|---|---|---|
| GET | `/api/v1/pecas` | PUBLIC | /;/search;/artisans/[slug] |
| POST | `/api/v1/pecas` | ARTESAO | /dashboard/pieces/new |
| GET | `/api/v1/pecas/{slug}` | PUBLIC | /pieces/[slug];/dashboard/pieces/[slug] |
| PATCH | `/api/v1/pecas/{slug}` | ARTESAO | /dashboard/pieces/[slug];/dashboard/pieces |
| DELETE | `/api/v1/pecas/{slug}` | ARTESAO | /dashboard/pieces |
| POST | `/api/v1/pecas/{slug}/reativacao` | ARTESAO | /dashboard/pieces |
| GET | `/api/v1/pecas/{slug}/historico` | PUBLIC | /orders;/orders/[id];/orders/[id]/review;/orders/[id]/mediation |
| GET | `/api/v1/pecas/{slug}/relacionadas` | PUBLIC | /pieces/[slug] |
| GET | `/api/v1/artesaos/{slug}/pecas` | PUBLIC | /artisans/[slug];/collectives/[slug];/pieces/[slug];/admin |
| GET | `/api/v1/artesaos/{slug}/pecas/painel` | ARTESAO | /dashboard/pieces |
| GET | `/api/v1/referencias` | PUBLIC | /search;/dashboard/pieces/new;/dashboard/pieces/[slug] |
| GET | `/api/v1/arquivos/pecas/{nome}` | PUBLIC | /pieces/[slug];/search |

### profile-service (40)

| Método | Caminho | Acesso | Tela |
|---|---|---|---|
| POST | `/api/v1/auth/login` | PUBLIC | /login |
| POST | `/api/v1/auth/cadastro` | PUBLIC | /login/register |
| POST | `/api/v1/auth/entrar` | PUBLIC | /login |
| POST | `/api/v1/auth/recuperacao` | PUBLIC | /login/recover |
| POST | `/api/v1/auth/redefinicao` | PUBLIC | /login/reset |
| POST | `/api/v1/auth/logout` | PUBLIC | menu da conta |
| POST | `/api/v1/auth/alterar-senha` | AUTHENTICATED | /account/details |
| GET | `/api/v1/usuario` | AUTHENTICATED | /account;/account/details |
| PATCH | `/api/v1/usuario` | AUTHENTICATED | /account/details |
| PUT | `/api/v1/usuario/imagem` | AUTHENTICATED | /account/details |
| DELETE | `/api/v1/usuario/imagem` | AUTHENTICATED | /account/details |
| GET | `/api/v1/usuario/enderecos` | AUTHENTICATED | /account/addresses;/checkout |
| POST | `/api/v1/usuario/enderecos` | AUTHENTICATED | /account/addresses;/checkout |
| GET | `/api/v1/usuario/enderecos/{id}` | AUTHENTICATED | /account/addresses |
| PATCH | `/api/v1/usuario/enderecos/{id}` | AUTHENTICATED | /account/addresses |
| DELETE | `/api/v1/usuario/enderecos/{id}` | AUTHENTICATED | /account/addresses |
| PATCH | `/api/v1/conta/{id}` | AUTHENTICATED | /account/details |
| GET | `/api/v1/artesaos` | PUBLIC | /;/videos;/orders;/admin |
| GET | `/api/v1/artesaos/{slug}` | PUBLIC | /artisans/[slug];/pieces/[slug];/orders/[id] |
| PATCH | `/api/v1/artesaos/{slug}` | ARTESAO_OR_ADMIN | /dashboard/settings |
| GET | `/api/v1/artesaos/{slug}/configuracoes` | ARTESAO | /dashboard/settings |
| PATCH | `/api/v1/artesaos/{slug}/configuracoes` | ARTESAO | /dashboard/settings |
| GET | `/api/v1/artesao/me` | ARTESAO | /dashboard;/dashboard/settings |
| PATCH | `/api/v1/artesao/me` | ARTESAO | /dashboard/settings |
| PUT | `/api/v1/artesao/me/imagem` | ARTESAO | /dashboard/settings |
| DELETE | `/api/v1/artesao/me/imagem` | ARTESAO | /dashboard/settings |
| GET | `/api/v1/artesao/selo` | ARTESAO | /dashboard/settings |
| POST | `/api/v1/artesao/selo` | ARTESAO | /dashboard/settings |
| GET | `/api/v1/arquivos/perfis/12345678-1234-1234-1234-123456789abc` | PUBLIC | /artisans/[slug];/dashboard/settings |
| GET | `/api/v1/arquivos/perfis/nao-uuid` | AUTHENTICATED | - |
| GET | `/api/v1/coletivos` | PUBLIC | /admin |
| POST | `/api/v1/coletivos` | ADMIN | - |
| GET | `/api/v1/coletivos/{slug}` | PUBLIC | /collectives/[slug] |
| GET | `/api/v1/admin/curadoria` | ADMIN | /admin/criteria |
| POST | `/api/v1/admin/curadoria/{id}/decisao` | ADMIN | /admin/criteria |
| GET | `/api/v1/admin/contas` | ADMIN | /admin/accounts |
| PATCH | `/api/v1/admin/contas/{id}/papel` | ADMIN | /admin/accounts |
| GET | `/api/v1/notificacoes` | AUTHENTICATED | menu da conta |
| POST | `/api/v1/notificacoes/leitura` | AUTHENTICATED | menu da conta |
| PATCH | `/api/v1/notificacoes/{id}/leitura` | AUTHENTICATED | menu da conta |

### commerce-service (22)

| Método | Caminho | Acesso | Tela |
|---|---|---|---|
| POST | `/api/v1/checkout` | AUTHENTICATED | /checkout |
| GET | `/api/v1/fretes` | PUBLIC | /pieces/[slug];/cart;/checkout |
| GET | `/api/v1/pedidos` | AUTHENTICATED | /orders |
| GET | `/api/v1/pedidos/{id}` | AUTHENTICATED | /orders/[id];/confirmation/[id] |
| PATCH | `/api/v1/pedidos/{id}/estado` | ARTESAO | /dashboard;/dashboard/sales |
| PATCH | `/api/v1/pedidos/{id}/recusar` | ARTESAO | /dashboard |
| PATCH | `/api/v1/pedidos/{id}/cancelar` | AUTHENTICATED | /orders/[id] |
| GET | `/api/v1/artesao/pedidos-pendentes` | ARTESAO | /dashboard |
| GET | `/api/v1/artesao/pedidos/{id}` | ARTESAO | /dashboard/orders/[id] |
| GET | `/api/v1/artesao/vendas` | ARTESAO | /dashboard;/dashboard/sales |
| GET | `/api/v1/artesao/vendas/relatorio` | ARTESAO | /dashboard/sales |
| GET | `/api/v1/artesao/painel/resumo` | ARTESAO | /dashboard |
| GET | `/api/v1/estado/sacola` | AUTHENTICATED | /cart;/checkout |
| PUT | `/api/v1/estado/sacola` | PUBLIC | /cart;/pieces/[slug] |
| POST | `/api/v1/sacola/revalidar` | AUTHENTICATED | /cart;/checkout |
| POST | `/api/v1/pagamentos/mercado-pago/notificacoes` | PUBLIC | - |
| POST | `/api/v1/checkout/cupom` | AUTHENTICATED | /checkout |
| GET | `/api/v1/admin/cupons` | ADMIN | /admin/discounts |
| POST | `/api/v1/admin/cupons` | ADMIN | /admin/discounts |
| GET | `/api/v1/admin/cupons/{id}` | ADMIN | /admin/discounts |
| PUT | `/api/v1/admin/cupons/{id}` | ADMIN | /admin/discounts |
| PATCH | `/api/v1/admin/cupons/{id}/situacao` | ADMIN | /admin/discounts |

### community-service (39)

| Método | Caminho | Acesso | Tela |
|---|---|---|---|
| GET | `/api/v1/pecas/{slug}/perguntas` | PUBLIC | /pieces/[slug] |
| POST | `/api/v1/pecas/{slug}/perguntas` | AUTHENTICATED | /pieces/[slug] |
| PATCH | `/api/v1/pecas/{slug}/perguntas/{id}` | ARTESAO | /pieces/[slug] |
| GET | `/api/v1/pedidos/{id}/conversa` | AUTHENTICATED | /orders/[id];/dashboard/messages |
| POST | `/api/v1/pedidos/{id}/conversa` | AUTHENTICATED | /orders/[id];/dashboard/messages |
| POST | `/api/v1/pedidos/{id}/conversa/leitura` | AUTHENTICATED | /dashboard/messages |
| GET | `/api/v1/pedidos/{id}/avaliacao` | AUTHENTICATED | /orders/[id];/orders/[id]/review |
| POST | `/api/v1/pedidos/{id}/avaliacao` | AUTHENTICATED | /orders/[id]/review |
| GET | `/api/v1/artesao/conversas` | ARTESAO | /dashboard;/dashboard/messages |
| GET | `/api/v1/videos` | PUBLIC | /videos;/dashboard/videos |
| POST | `/api/v1/videos` | PUBLIC | /dashboard/videos |
| GET | `/api/v1/videos/{id}` | PUBLIC | /dashboard/videos/[id] |
| PATCH | `/api/v1/videos/{id}` | AUTHENTICATED | /dashboard/videos/[id] |
| DELETE | `/api/v1/videos/{id}` | AUTHENTICATED | /dashboard/videos |
| GET | `/api/v1/videos/{id}/comentarios` | PUBLIC | /videos |
| POST | `/api/v1/videos/{id}/comentarios` | PUBLIC | /videos |
| POST | `/api/v1/videos/{id}/visualizacoes` | PUBLIC | /videos |
| GET | `/api/v1/videos/{id}/arquivo` | PUBLIC | /videos |
| PUT | `/api/v1/videos/{id}/arquivo` | AUTHENTICATED | /dashboard/videos |
| GET | `/api/v1/videos/{id}/capa` | PUBLIC | /videos |
| PUT | `/api/v1/videos/{id}/capa` | AUTHENTICATED | /dashboard/videos |
| GET | `/api/v1/admin/mediacoes` | AUTHENTICATED | /admin/mediations;/orders/[id]/mediation;/dashboard;/dashboard/disputes |
| POST | `/api/v1/admin/mediacoes` | AUTHENTICATED | /orders/[id]/mediation |
| PATCH | `/api/v1/admin/mediacoes/{id}` | ADMIN | /admin/mediations |
| POST | `/api/v1/admin/mediacoes/{id}/decisao` | ADMIN | /admin/mediations |
| POST | `/api/v1/admin/mediacoes/{id}/reprocessar-entrega` | ADMIN | /admin/mediations |
| POST | `/api/v1/admin/mediacoes/{id}/cancelamento` | AUTHENTICATED | /orders/[id]/mediation;/admin/mediations |
| GET | `/api/v1/admin/videos` | ADMIN | /admin/videos |
| POST | `/api/v1/admin/videos/{id}/suspensao` | ADMIN | /admin/videos |
| POST | `/api/v1/admin/videos/{id}/reativacao` | ADMIN | /admin/videos |
| GET | `/api/v1/estado/favoritos` | AUTHENTICATED | /favorites |
| PUT | `/api/v1/estado/favoritos` | PUBLIC | /favorites;/pieces/[slug] |
| GET | `/api/v1/estado/historicoBusca` | AUTHENTICATED | /search |
| PUT | `/api/v1/estado/historicoBusca` | PUBLIC | /search |
| GET | `/api/v1/estado/videosCurtidos` | AUTHENTICATED | /videos |
| PUT | `/api/v1/estado/videosCurtidos` | PUBLIC | /videos |
| GET | `/api/v1/estado/videosSalvos` | AUTHENTICATED | /videos |
| PUT | `/api/v1/estado/videosSalvos` | PUBLIC | /videos |
| GET | `/api/v1/artesaos/{slug}/reputacao` | PUBLIC | /artisans/[slug];/pieces/[slug] |

### events-service (6)

| Método | Caminho | Acesso | Tela |
|---|---|---|---|
| GET | `/api/v1/eventos` | PUBLIC | /events |
| POST | `/api/v1/eventos` | ORGANIZADOR | /events/new |
| GET | `/api/v1/eventos/{slug}` | PUBLIC | /events/[slug] |
| GET | `/api/v1/admin/eventos` | ADMIN | /admin/events |
| GET | `/api/v1/admin/eventos/{slug}` | ADMIN | /admin/events |
| POST | `/api/v1/admin/eventos/{slug}/decisao` | ADMIN | /admin/events |

