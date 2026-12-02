# Declaração de uso de IA do projeto Balaio

Declaração geral do Projeto Integrador Origem, cobrindo o frontend e todos os serviços do backend. O detalhe do
frontend continua em [`Balaio-Front/Frontend/docs/uso-de-ia.md`](https://github.com/balaio-projeto/Balaio-Front/blob/develop/Frontend/docs/uso-de-ia.md),
e esta declaração o inclui.

---

## 1. Declaração geral

A equipe utilizou ferramentas de Inteligência Artificial durante o desenvolvimento do Projeto Integrador?

- [x] Sim
- [ ] Não

A IA foi usada como apoio em todo o sistema: frontend, serviços do backend, documentação, testes e infraestrutura
local. Todo conteúdo incorporado foi revisado, testado e adaptado pelos integrantes.

---

## 2. Ferramentas utilizadas

| Ferramenta | Finalidade de uso | Integrantes que utilizaram |
|---|---|---|
| Claude | Frontend, backend, documentação, testes e infraestrutura local | Gabriel Henrique, Lucas Chaves |
| ChatGPT | Frontend: dúvidas de TypeScript e React, componentes, telas e correção de erros. Backend: dúvidas e correção de erros, código de endpoints e regras de negócio, testes automatizados e documentação | Lucas Chaves, Allysson Fellype, Diogo Felipe, Fernando Marinho, Matheus Andrade |
| Gemini | Revisão de rotas e mensagens de erro da Fake API (frontend) | Allysson Fellype |

Em todo o backend, a revisão do que a IA sugeriu seguiu o mesmo processo: testes automatizados (Maven, unidade e
integração) antes de subir, revisão em pull request por outro integrante antes do merge e teste manual da API
(Postman, Swagger ou pelas telas do frontend).


---

## 3. Uso por sistema

| Sistema | Uso de IA | Integrantes | Revisão feita pela equipe |
|---|---|---|---|
| Frontend (`Balaio-Front`) | Detalhado na declaração do frontend | Ver declaração do frontend | Ver declaração do frontend |
| `api-gateway` | Dúvidas e correção de erros, rotas e filtros de segurança, testes e documentação. Swagger UI público em `/docs`, exemplos e seção de autenticação no `openapi.yaml` | Lucas Chaves (ChatGPT e Claude); Gabriel Henrique (Claude, Swagger) | Testes automatizados (349 passando, incluindo `DocumentacaoPublicaTests`), revisão em pull request e teste manual da API |
| `catalog-service` | Dúvidas e correção de erros, endpoints e regras do catálogo, testes e documentação. Cache Redis da vitrine e das peças relacionadas | Matheus Andrade (ChatGPT); Gabriel Henrique (Claude, cache) | Testes automatizados (85 passando, 5 deles contra Redis real), revisão em pull request e teste manual da API |
| `profile-service` | Dúvidas e correção de erros, endpoints e regras de conta, testes e documentação | Fernando Marinho (ChatGPT) | Testes automatizados, revisão em pull request e teste manual da API |
| `commerce-service` | Dúvidas e correção de erros, endpoints e regras de pedido e pagamento, testes, documentação e fila de e-mails | Allysson Fellype (ChatGPT) | Testes automatizados, revisão em pull request e teste manual da API |
| `community-service` | Dúvidas e correção de erros, endpoints e regras de avaliações, mediação e vídeos, testes e documentação | Gabriel Henrique (Claude) | Testes automatizados, revisão em pull request e teste manual da API |
| `events-service` | Dúvidas e correção de erros, endpoints e regras de eventos, testes e documentação | Diogo Felipe (ChatGPT) | Testes automatizados, revisão em pull request e teste manual da API |
| `platform` | Docker Compose, scripts e documentação. Redis no Compose, `.env.example` dos serviços, `docs/arquitetura.md` e `docs/api.md` | Lucas Chaves (ChatGPT e Claude); Gabriel Henrique (Claude) | Subida da pilha local com Docker Compose, revisão em pull request e teste manual da API |

---

## 4. Registro dos principais usos no backend e na plataforma

O registro do frontend está na declaração do frontend. Aqui ficam os usos do backend e da plataforma.

| Data | Ferramenta | Uso realizado | Parte do projeto impactada | Resultado incorporado? | Revisão feita pela equipe |
|---|---|---|---|---|---|
| out–nov/2026 | ChatGPT e Claude | Dúvidas e correção de erros, rotas, filtros de segurança, Compose e scripts | `api-gateway`, `platform` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| out–nov/2026 | ChatGPT | Dúvidas e correção de erros, endpoints e regras de conta, testes e documentação | `profile-service` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| nov/2026 | ChatGPT | Dúvidas e correção de erros, endpoints e regras do catálogo, testes e documentação | `catalog-service` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| nov/2026 | ChatGPT | Dúvidas e correção de erros, endpoints e regras de pedido e pagamento, fila de e-mails, testes e documentação | `commerce-service` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| nov/2026 | ChatGPT | Dúvidas e correção de erros, endpoints e regras de eventos, testes e documentação | `events-service` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| nov–dez/2026 | Claude | Dúvidas e correção de erros, endpoints e regras de avaliações, mediação e vídeos, testes e documentação | `community-service` | Parcialmente | Testes automatizados, revisão em pull request e teste manual da API |
| 02/12/2026 | Claude | Comparação do sistema com os requisitos do Notion da disciplina e plano de correção | `PLANO-DESENVOLVIMENTO-WEB-ORIGEM.md` | Sim | Conferido com o Notion e com o código |
| 02/12/2026 | Claude | `.env.example` de cada serviço, a partir das variáveis do `application.yaml` | Raiz dos seis serviços | Sim | Conferido com o `application.yaml` de cada serviço; revisão em pull request |
| 02/12/2026 | Claude | Documentação da arquitetura (diagrama e justificativa de cada serviço) e da API | `platform/docs/arquitetura.md`, `platform/docs/api.md` | Sim | Rotas geradas da matriz do gateway; revisão em pull request |
| 02/12/2026 | Claude | Cache Redis na vitrine do catálogo, tolerante à queda do Redis, com ADR-008 e medição antes e depois | `catalog-service`, `platform/docker-compose.yml`, `platform/docs/adr/` | Sim | Testes automatizados; medição com p95 de 216,8 ms para 21,3 ms com 50 usuários; revisão em pull request |
| 02/12/2026 | Claude | Swagger UI público no gateway e repasse de `/docs` pelo frontend | `api-gateway`, `Balaio-Front/Frontend/src/app/docs` | Sim | Testes automatizados; revisão em pull request |

---

## 5. Prompts ou descrições relevantes

### Exemplo 1: cache da vitrine

Prompt ou descrição:

> Implementar cache com Redis na listagem da vitrine e nas peças relacionadas do catálogo, invalidando ao publicar,
> editar, reservar ou vender peça, e sem derrubar o serviço se o Redis cair.

Como a resposta foi utilizada:

> O cache foi adotado só para a vitrine sem busca por texto e para as peças relacionadas. Durante os testes, a
> limpeza do cache se mostrou assíncrona nesta versão do Spring Data Redis: logo depois de limpar, a entrada antiga
> ainda aparecia. A implementação foi trocada para a limpeza síncrona (`invalidate`). A primeira medição de desempenho
> foi descartada porque o processo antigo, sem cache, continuou servindo as requisições; a medição foi refeita.

---

## 6. Partes do projeto que tiveram apoio de IA

- [x] Entendimento do problema
- [x] Pesquisa técnica
- [x] Prototipação de telas
- [x] Estruturação do frontend
- [x] Componentização
- [x] Tipagem TypeScript
- [x] Consumo de API
- [x] Fake API
- [x] Backend
- [x] Banco de dados
- [x] Autenticação
- [x] Carrinho
- [x] Pedidos
- [ ] Recomendação
- [x] Processamento assíncrono
- [x] Cache
- [x] Testes
- [x] Documentação
- [x] README
- [ ] Deploy
- [x] Correção de bugs
- [x] Outro: acessibilidade e responsividade

---

## 7. Validação humana

A equipe declara que:

- [x] Todo código gerado ou sugerido por IA foi revisado pelos integrantes.
- [x] O código incorporado foi testado antes da entrega.
- [x] A equipe compreende as partes implementadas com apoio de IA.
- [x] A equipe está apta a explicar tecnicamente as decisões tomadas.
- [x] Nenhuma parte relevante foi incorporada sem análise, adaptação ou validação.
- [x] As limitações, erros ou sugestões inadequadas da IA foram avaliadas pela equipe.

---

## 8. Limitações e problemas encontrados

- A limpeza do cache Redis sugerida inicialmente (`clear`) é assíncrona nesta versão do Spring Data Redis. Foi
  trocada por `invalidate`, que remove as entradas antes da próxima leitura.
- A primeira medição com cache não valia: o processo antigo continuava na porta e a versão com cache nem subiu. A
  medição foi refeita, com confirmação de que o Redis estava sendo usado.
- Para o frontend, ver a seção de limitações da declaração do frontend.

---

## 9. Responsabilidade da equipe

A equipe declara que todo conteúdo entregue no projeto foi revisado, compreendido e validado pelos integrantes.

A equipe reconhece que o uso de IA não substitui a responsabilidade técnica sobre o projeto e que todos os
integrantes devem ser capazes de explicar as funcionalidades, decisões técnicas, código, integrações e documentação
entregues.

**Integrantes:**

- Allysson Fellype
- Diogo Felipe
- Fernando Marinho
- Gabriel Henrique
- Lucas Chaves
- Matheus Andrade