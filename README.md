# Desafio SQL — Dataset Olist (Brazilian E-Commerce)

Este repositório reúne as consultas desenvolvidas ao longo do desafio, organizadas em blocos por tópico, usando o dataset público da Olist carregado em um banco Postgres (schema `public`, database `neondb`).

## Como rodar

1. Crie um banco Postgres (o desafio usou o Neon) e importe os CSVs do [dataset público da Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) no schema `public`, mantendo os nomes originais das tabelas (`olist_orders_dataset` etc.).
2. Abra cada `bloco_X.sql` no seu cliente SQL (DBeaver, psql) e execute as consultas na ordem.

## Estrutura dos blocos

| Bloco | Tópico |
|---|---|
| A | SELECT básico (filtros, ordenação, DISTINCT) |
| B | JOINs entre as tabelas do dataset |
| C | Funções agregadas + GROUP BY + HAVING |
| D | Subqueries (correlacionadas e não correlacionadas) |
| E | CASE WHEN |
| F | CTE (Common Table Expressions) |
| G | Views |
| I | Window functions |

## Principais aprendizados

Depois de concluir o desafio, ficou claro o quanto colocar a mão na massa é essencial para aprender a programar de verdade, linha por linha. Entender cada comando, o contexto por trás dele e a forma como o banco de dados está estruturado só acontece quando a gente se depara com os desafios na prática — não tem como só ler sobre isso.

Como alguém que está em processo de aprendizado, fico animado com os próximos passos: assistir às aulas do curso e depois colocar em prática no desafio permitiu aprender de fato — e reviver muitas funcionalidades da programação que estavam "adormecidas" na memória.

Ter tido um e-commerce em 2019 também ajudou bastante na execução da tarefa: muito do que esse banco de dados apresentava — pedidos, pagamentos, itens, frete, avaliações — já era, de certa forma, familiar, o que tornou mais fácil entender a lógica de negócio por trás de cada tabela.

## Insights técnicos sobre o dataset

Ao longo da construção das consultas, alguns detalhes da modelagem do dataset Olist exigiram atenção e valem registro, porque mudam o resultado se passarem despercebidos:

- **`customer_id` não é o cliente, é o pedido.** No dataset Olist, cada pedido gera um `customer_id` novo — quem representa a mesma pessoa em compras diferentes é o `customer_unique_id`. Qualquer análise de "gasto por cliente" ou "clientes recorrentes" que agrupe por `customer_id` está, na prática, agrupando por pedido, o que esconde o comportamento de quem compra mais de uma vez.

- **A avaliação é do pedido, não do item.** A tabela de reviews (`olist_order_reviews_dataset`) associa a nota a um pedido inteiro, não a um produto específico. Isso tem duas consequências: (1) ao juntar reviews com itens do pedido para analisar por categoria, um pedido com mais de um item da mesma categoria duplica a review — por isso usamos `COUNT(DISTINCT review_id)` em vez de `COUNT(review_id)`; e (2) um pedido com itens de categorias diferentes faz a mesma nota "contar" para mais de uma categoria, uma limitação inerente ao modelo de dados, não um erro de consulta.

- **Cuidado com fan-out ao juntar tabelas de granularidade diferente.** Um pedido pode ter vários itens e várias formas de pagamento. Juntar `order_items` e `order_payments` diretamente multiplica as linhas (cada item aparece uma vez por forma de pagamento do pedido). Na `vw_pedidos_completos`, resolvemos isso pré-agregando o pagamento por pedido antes do JOIN, mantendo a view no grão de item sem inflar valores.

- **A tabela de reviews exigiu tratamento antes da importação.** O CSV original gerava erro de "Un-terminated quoted field" no importador do DBeaver, por causa de aspas e quebras de linha dentro dos comentários de avaliação. Foi necessário reprocessar o arquivo com o módulo `csv` do Python, padronizando as aspas (`fix_reviews_csv.py`), antes de conseguir carregar a tabela.

- **"Estado" pode significar coisas diferentes.** Em análises de vendedor (ranking, participação por faturamento), é preciso decidir explicitamente se "estado" é o do vendedor (`seller_state`) ou o do cliente (`customer_state`) — os dois existem na base e respondem perguntas de negócio diferentes (onde o vendedor está vs. para onde ele vende).

## Observação sobre dependências

Algumas consultas (Bloco C item 4, Bloco D item 2, Bloco F item 2, Bloco G view 2) dependem da tabela `olist_order_reviews_dataset` e foram escritas para rodar assim que ela estiver importada.
