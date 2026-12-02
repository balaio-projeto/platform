# ADR-008: Adotar cache Redis na vitrine e nas peças relacionadas do catálogo

- **Status:** Proposta. Substitui, na parte de cache, o [ADR-003](adr-003-manter-as-consultas-do-catalogo-otimizadas-no-postgresql-sem-introduzir-cqrs-ou-cache.md).
- **Data:** 2026-12-02
- **Autor:** `PREENCHER`
- **Projeto:** Origem · marketplace da economia criativa e do artesanato de Pernambuco

## Contexto

O ADR-003 decidiu não usar cache no catalog-service, porque a vitrine medida com uma requisição por vez ficava bem
abaixo da meta de 300 ms no p95. Dois fatos mudaram:

1. A disciplina de Desenvolvimento Web exige cache em ponto crítico da aplicação, com evidência de onde foi aplicado e
   por quê.
2. A medição sob carga concorrente, que o ADR-003 não fez, mostra a vitrine perto do limite. Com 50 usuários
   simultâneos e 21 mil peças no banco, o p95 de `GET /api/v1/pecas` chega a 217 ms, e a vazão para em cerca de
   320 requisições por segundo. O gargalo é o PostgreSQL: cada requisição faz uma contagem e uma consulta paginada.

A vitrine é a página mais acessada e quase sempre a mesma para todos os visitantes (primeira página, filtros do menu).
As peças relacionadas, mostradas em toda página de peça, mudam pouco.

## Decisão

Usar Redis como cache de leitura no catalog-service, por meio do Spring Cache, em dois pontos:

| Cache | Operação | Chave | Validade |
|---|---|---|---|
| `vitrine` | `ListarPecasService.listar` | filtros + página + tamanho + ordenação | 60 s |
| `relacionadas` | `ConsultarPecaService.relacionadas` | slug + limite | 120 s |

Regras:

- **Busca por texto livre (`q`) não entra no cache.** Ela tem chaves demais e depende da lista de artesãos do
  profile-service.
- **Invalidação depois do commit.** As duas caches são esvaziadas depois do commit de qualquer escrita que muda a
  vitrine: criar, editar, inativar ou reativar peça e reservar, liberar ou expirar reserva. A limpeza usa a porta
  `InvalidarVitrinePort`, registrada como sincronização da transação. Se a transação for desfeita, nada é limpo.
- **Limpeza síncrona.** Usa `Cache.invalidate()`. Nesta versão do Spring Data Redis, `clear()` é assíncrono e deixava a
  entrada antiga visível logo depois da limpeza, como mostrou o teste `invalidacaoSoOcorreDepoisDoCommit`.
- **Redis é opcional.** Com `CATALOG_CACHE_ENABLED=false` (padrão), o serviço usa um `NoOpCacheManager` e não conecta
  no Redis. Ligado, falhas do Redis são registradas como aviso e a requisição segue pelo banco (`TolerarFalhaDoCache`).
  Os comandos são recusados na hora quando não há conexão (`REJECT_COMMANDS`), com timeout de 300 ms, e o health check
  não depende do Redis.
- **Peça única continua segura.** A reserva e a cotação do checkout leem o banco com `FOR UPDATE` e nunca passam pelo
  cache. No pior caso, a vitrine mostra por alguns instantes uma peça que acabou de ser reservada; a compra é recusada
  no checkout.
- **Valores serializados com Java (JDK).** As chaves usam o prefixo `balaio:catalog:v1:`. Para mudar o formato,
  troque o `v1`.
- **Redis no Compose:** `catalog-redis`, sem persistência, com 128 MB e descarte das chaves menos usadas
  (`allkeys-lru`).

## Medição

Roteiro: `platform/scripts/benchmark-http/vitrine-cache.ps1` (k6, `GET /api/v1/pecas?tamanho=12` direto no catálogo,
mesmo cenário da medição de 24/11). Cada modo rodou num processo novo do catálogo, com o Redis esvaziado antes.
Foram 1, 10 e 50 usuários virtuais constantes, 10 s de aquecimento descartados e 5 repetições de 30 s. Os dados brutos
estão em `platform/docs/benchmark/cache/`.

Ambiente: AMD Ryzen 7 5700X (8 núcleos), 32 GB, Windows 11, Docker Desktop 29.8, OpenJDK 25.0.2 (catálogo fora de
container), PostgreSQL 18.6 e Redis 7.4 em container, 21.030 peças (18.927 públicas). Cliente, serviço, banco e cache
na mesma máquina.

Latência (média ± desvio padrão das 5 repetições) e vazão (mediana das repetições, requisições por segundo):

| Usuários | Modo | p50 | p95 | p99 | Vazão |
|---:|---|---:|---:|---:|---:|
| 1 | sem cache | 21,1 ± 0,5 ms | 25,8 ± 1,4 ms | 30,9 ± 2,5 ms | 46 |
| 1 | com cache | 1,9 ± 0,1 ms | 2,7 ± 0,3 ms | 3,5 ± 0,6 ms | 424 |
| 10 | sem cache | 29,6 ± 1,4 ms | 47,8 ± 5,6 ms | 70,6 ± 13,1 ms | 307 |
| 10 | com cache | 3,0 ± 0,4 ms | 5,1 ± 0,8 ms | 7,5 ± 1,4 ms | 1.452 |
| 50 | sem cache | 145,5 ± 6,3 ms | 216,8 ± 23,1 ms | 283,2 ± 25,4 ms | 321 |
| 50 | com cache | 11,4 ± 2,0 ms | 21,3 ± 2,0 ms | 29,3 ± 4,3 ms | 3.098 |

No modo com cache, o Redis registrou 767.817 acertos e 181 faltas: 99,98% das leituras vieram do cache.

Interpretação:

- **O ganho vem de não ir ao banco.** Com o cache, o p95 cai cerca de 10 vezes em todos os níveis de carga.
- **A vazão deixa de ser limitada pelo PostgreSQL.** Com 50 usuários, sobe de cerca de 320 para cerca de
  3.100 requisições por segundo.
- **Este é o melhor caso.** O roteiro repete sempre a mesma página, então quase tudo é acerto. Na vida real, a primeira
  página e os filtros do menu concentram o acesso, mas buscas por texto e páginas distantes continuam indo ao banco
  (as buscas por texto, por decisão).
- **As 181 faltas** são as expirações de 60 s. A cada expiração, as requisições que chegam juntas vão todas ao banco
  até a primeira regravar a entrada. Com essa carga, isso não pesou.
- **Falhas de conexão do medidor.** De 0,002% a 0,06% das requisições falharam com `dial: i/o timeout` entre o
  container do k6 e o host. Aconteceu nos dois modos, mais com cache porque o volume foi 5 a 9 vezes maior. É limite da
  rede do Docker Desktop no Windows, não erro do serviço: o catálogo não registrou erro. Essas falhas seguram usuários
  virtuais por alguns segundos e explicam a variação grande da vazão com cache (de 160 a 2.871 requisições por segundo
  em repetições de 10 usuários). Por isso a vazão usa mediana.
- **Primeira tentativa descartada.** Uma primeira rodada "com cache" foi invalidada: o processo sem cache continuou na
  porta e a versão com cache não subiu. As diferenças de 10% a 20% daquela rodada eram só o aquecimento do Java. Na
  rodada válida, cada modo subiu num processo novo e o uso do Redis foi conferido antes e depois.

## Consequências

Positivas:

- Vitrine e peças relacionadas respondem em poucos milissegundos, e o banco fica livre para escritas, buscas e
  checkout.
- O serviço continua funcionando sem Redis, e o cache pode ser desligado por variável de ambiente.
- A reserva de peça única não muda: continua consistente no banco.

Negativas:

- Mais um componente para subir e monitorar (Redis no Compose e no deploy).
- Por até 60 s (vitrine) ou 120 s (relacionadas), pode aparecer dado velho em casos raros: uma leitura que começou
  antes do commit e grava no cache depois da limpeza. O checkout continua correto.
- Mudanças de avaliação de peça feitas fora do catálogo só aparecem depois que a entrada expira.
- Valores em serialização Java ficam acoplados às classes `Peca`, `PaginaPecas`, `FotoPeca` e `MedidasPeca`, que
  passaram a ser `Serializable`. Mudança de formato pede troca do prefixo das chaves.

## Alternativas consideradas

- **Cache em memória do próprio processo (Caffeine):** mais simples, mas cada réplica teria a sua cópia, e a limpeza
  depois de uma escrita não alcançaria as outras réplicas.
- **Cache HTTP no gateway ou no frontend:** não sabe quando uma peça muda, então só restaria a expiração por tempo.
- **Índices novos no PostgreSQL:** continuam úteis para busca por texto e faixa de preço (ver ADR-003), mas não tiram o
  custo de contagem e consulta por requisição na vitrine sob carga.

## Verificação

- `CacheVitrineRedisTest`, com Redis real em container; roda com `CATALOG_REDIS_TEST=true`. Confere que:
  - a segunda listagem igual não vai ao banco;
  - criar e excluir peça limpam o cache;
  - filtros diferentes geram entradas diferentes;
  - busca por texto não entra no cache;
  - as relacionadas vêm do cache;
  - a limpeza só acontece depois do commit e não acontece em rollback.
- `CacheVitrineSemRedisTest`: com o cache ligado e o Redis inalcançável, vitrine, relacionadas, criação e exclusão
  continuam funcionando, cada uma em menos de 3 s.
- Medição antes e depois: tabela acima e `platform/docs/benchmark/cache/`.
