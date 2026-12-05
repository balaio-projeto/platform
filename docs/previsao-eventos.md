# Demonstração da previsão para eventos

## Preparação

1. No checkout Smart_City, siga [o roteiro da pipeline](../../Smart_City/docs/previsao-balaio.md). Ative o ambiente Python, configure as conexões Atlas e Neon da disciplina, instale o esquema e execute o fluxo. O Prefect roda na máquina que hospeda o Smart_City. Use `python orchestration_previsao.py` para o disparo manual e `python orchestration_previsao.py --serve` para o deployment. Acompanhe o estado e os logs na UI do Prefect.
2. Conceda acesso ao leitor PostgreSQL apenas na view previsao.leitura_horaria_v1. No .env local de platform, configure EVENTOS_PREVISAO_HABILITADA=true, EVENTOS_PREVISAO_USUARIO, EVENTOS_PREVISAO_SENHA e EVENTOS_PREVISAO_JDBC_URL no formato `jdbc:postgresql://<endpoint>:5432/<banco>?sslmode=verify-full`. O valor padrão de atualidade é 12 horas. EVENTOS_PREVISAO_TIMEOUT_SEGUNDOS controla os limites JDBC de conexão, login, socket e consulta, com padrão de 2 segundos.
3. Na raiz de platform, execute `docker compose --profile extended up -d --build`. O checkout auxiliar usa os contextos padrão ../events-service e ../Balaio-Front/Frontend. Quando houver um checkout auxiliar de commerce-service, ajuste COMMERCE_CONTEXT para ../commerce-service-smart-city. Quem não tiver acesso à previsão pode deixar EVENTOS_PREVISAO_HABILITADA=false e omitir as credenciais. Para desativar um ambiente existente, altere a variável e recrie o events-service com `docker compose --profile extended up -d events-service`.

## Verificação do piloto

Abra [Feira de Artesanato do Recife Antigo](http://localhost:4321/events/feira-de-artesanato-do-recife-antigo). A agenda inicial tem 6 de dezembro de 2026, das 14h às 20h. Use esse slug se a data estiver na janela apresentada. Caso contrário, submeta uma feira de teste em Recife para o dia seguinte pelo fluxo do organizador e aprove-a como administrador no ambiente de demonstração. Use horário estruturado, coordenadas em Recife e indique que se trata de um evento de teste.

Confira a resposta pública pelo gateway em `http://localhost:8080/api/v1/eventos/<slug>`. O campo dados.previsao aparece apenas no detalhe e com o recurso habilitado. A listagem e a moderação seguem as regras existentes.

Escolha uma hora integral da agenda. Por exemplo, 14h–15h em Recife termina às 18h UTC. Consulte o ID do lote no log, encontre o carimbo de 18h UTC no documento Atlas e leia a mesma linha da view no Neon. Compare a coleta, a faixa de temperatura e o total reconstruído com as horas da agenda. Para rastrear a maior probabilidade exibida, compare a hora indicada na tela com a coluna probabilidade_pct do carimbo de fim daquela hora. Repita a carga e depois confira que uma janela nova substitui a leitura anterior. O roteiro do Smart_City traz as consultas e o teste de precedência.

A tela usa o fuso do ponto e identifica uma previsão regional. Quando há um par de horários válidos, ele é aplicado por dia, já que o domínio guarda um par para todo o evento. Datas sem horário completo ou com um par sem duração crescente geram resumo diário. Temperatura usa amostras dentro do período, com fim exclusivo. Precipitação e probabilidade só usam horas inteiras dentro do período. Um intervalo fracionado é parcial, sem rateio. Acumular milímetros exige cobertura integral da agenda daquele dia e dados em todas as horas. O pico de probabilidade é de uma hora, com desempate pela primeira hora, e descreve somente essa hora.

Em telas estreitas, confira se os resumos ficam legíveis e se os títulos e rótulos podem ser lidos em ordem. Com o recurso desativado, confirme a abertura da feira e a ausência do bloco. Com o recurso ligado e o banco de previsão fora do ar, o detalhe ainda abre e identifica indisponibilidade. Abra uma feira pendente pela URL pública para confirmar o 404.

## Teste reproduzível no navegador

Em Balaio-Front/Frontend, com o Chrome instalado, aponte PREVISAO_E2E_GATEWAY para a origem do gateway e PREVISAO_E2E_FRONTEND para a origem do frontend. Execute `npx --no-install tsx --test tests/previsao-gateway.test.ts`. O padrão usa a feira de Recife e espera DISPONIVEL. Use PREVISAO_E2E_SLUG para outro evento e PREVISAO_E2E_ESTADO para testar um estado específico. Para verificar uma resposta que omite o campo, use SEM_CAMPO. PREVISAO_E2E_CAPTURAS pode apontar para um diretório de capturas.

### Evidência de 5 de dezembro de 2026

O lote recife-pe:open-meteo:20261205T00Z veio da Open-Meteo e foi conferido em MongoDB e PostgreSQL locais. Após reexecutar a janela pelo deployment, havia um documento bronze e 169 linhas prata. O carimbo 18h UTC de 6 de dezembro tinha 28,7 °C, 0 mm e 31% no bronze e na prata. O detalhe publicado pelo gateway exibiu 27 a 29,2 °C, 0,2 mm no evento e pico horário de 31%, das 14h às 15h locais.

A infraestrutura de teste executou o deployment de seis horas por disparo programado manualmente e uma execução automática de teste com cadência de um minuto no Prefect local. A precedência de um lote novo foi testada com dados de teste no PostgreSQL. O esquema e o cadastro recife-pe foram verificados no Neon da disciplina. O MongoDB Atlas ultrapassou o limite de conexão no handshake TLS. A demonstração integrada com Atlas e carga da previsão no Neon fica pendente de acesso ao Atlas e da credencial dedicada de leitura no Neon.

## Uso acadêmico e comercial

O piloto acadêmico usa o endpoint gratuito e atribui a fonte Open-Meteo. Antes de ativação comercial, confirme o enquadramento do Balaio e contrate o plano aplicável, incluindo a configuração do endpoint reservado. O plano gratuito é destinado a uso não comercial e os dados exigem atribuição conforme CC BY 4.0. [Termos da Open-Meteo](https://open-meteo.com/en/terms).
