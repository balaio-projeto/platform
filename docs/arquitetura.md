# Arquitetura do Balaio

Marketplace da economia criativa e do artesanato de Pernambuco. O frontend em Next.js fala só com o `api-gateway`, que valida o JWT e encaminha a chamada ao serviço dono do assunto. Cada serviço tem seu próprio PostgreSQL.

## Diagrama

```mermaid
flowchart LR
    navegador[Navegador] --> front[Frontend<br/>Next.js 16 + TypeScript]
    front -->|/api/v1/**| gw[api-gateway<br/>Spring Boot :8080]

    gw --> profile[profile-service :8082]
    gw --> catalog[catalog-service :8081]
    gw --> commerce[commerce-service :8083]
    gw --> community[community-service :8084]
    gw --> events[events-service :8085]

    profile --- pdb[(profile-db)]
    catalog --- cdb[(catalog-db)]
    commerce --- kdb[(commerce-db)]
    community --- mdb[(community-db)]
    events --- edb[(events-db)]

    commerce -->|cotação, reserva, confirmação| catalog
    commerce -->|contato, origem do frete| profile
    community -->|pedidos, decisão de mediação| commerce
    catalog -->|artesão logado| profile
    profile -->|peças publicadas na curadoria| catalog

    commerce --> mp[Mercado Pago]
    commerce --> me[Melhor Envio]
    commerce --> smtp[SMTP]
    profile --> smtp
    catalog --> s3[(S3 de fotos)]
    community --> s3
```

## Tecnologias

| Camada | Tecnologia |
|---|---|
| Frontend | Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS 4, Recharts, Leaflet |
| Backend | Java com Spring Boot, um serviço por domínio, arquitetura em portas e adaptadores |
| Banco | PostgreSQL por serviço, migrations com Flyway |
| Autenticação | JWT RS256 emitido pelo `profile-service`; os demais serviços validam com a chave pública |
| Entre serviços | HTTP síncrono em `/internal/v1/**`, protegido por `X-Balaio-Service-Token` |
| Assíncrono | Filas em tabelas do PostgreSQL com `@Scheduled`, `FOR UPDATE SKIP LOCKED` e retry exponencial |
| Documentação da API | OpenAPI (springdoc em cada serviço e `api-gateway/docs/openapi.yaml`) |
| Ambiente | Docker Compose em `platform/` e deploy no Dokploy |

## Por que cada serviço existe

| Serviço | Responsabilidade | Por que separado |
|---|---|---|
| `api-gateway` | Entrada única, validação de JWT, CORS e matriz de rotas | Segurança e roteamento em um só lugar |
| `profile-service` | Identidade, cadastro, login, endereços, notificações, curadoria de artesãos | Ciclo de vida e segurança próprios |
| `catalog-service` | Vitrine, busca, peças, fotos e reserva de peça única | Leitura pesada e consistência própria da peça única |
| `commerce-service` | Sacola, checkout, pedidos, pagamento, frete, cupons e e-mails | Integrações externas instáveis e filas |
| `community-service` | Avaliações, perguntas, mediação e vídeos | Ritmo de mudança independente e mídia |
| `events-service` | Agenda de eventos e moderação | Domínio isolado do comércio |

## Fluxo do pedido

1. A sacola é salva no `commerce-service` (`/api/v1/estado/sacola`) e revalidada contra o catálogo.
2. O checkout reserva a peça no `catalog-service` e calcula preço e frete no servidor.
3. O pagamento passa pelo Mercado Pago. O webhook é guardado em `pagamento_notificacoes` e processado por `PagamentosAgendados`.
4. A confirmação consome a reserva e o pedido aparece para o ateliê.
5. Cada mudança de estado enfileira e-mails em `pedido_emails`, enviados por `EmailsPedidoAgendados`, com notificação no `profile-service`.

## Decisões registradas

Os ADRs estão em [`adr/`](adr/). Os principais: portas e adaptadores no catálogo (001), confirmação de pagamento por eventos e conciliação (002), consultas do catálogo no PostgreSQL (003), mídia da comunidade em bucket privado (004), login síncrono (005), frete por portas e adaptadores (006) e contrato HTTP/JSON entre navegador e servidor (007).

## Riscos assumidos

- Chamadas síncronas entre serviços criam acoplamento temporal.
- A fila em tabela cresce e depende de limpeza; várias réplicas do worker dependem do `SKIP LOCKED`.
- Ainda não há cache nem recomendação personalizada (ver `PLANO-DESENVOLVIMENTO-WEB-ORIGEM.md`).
