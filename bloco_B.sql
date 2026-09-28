-- 1. Relatório de itens vendidos: categoria do produto (traduzida para inglês),
--    valor do item e cidade do vendedor responsável pela venda.

SELECT
    oi.order_id,
    oi.order_item_id,
    t.product_category_name_english AS categoria_produto,
    oi.price AS valor_item,
    s.seller_city AS cidade_vendedor
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id;


-- 2. Pedidos entregues com atraso: data de entrega real posterior à data
--    estimada. Inclui a localização do cliente via join com customers.

SELECT
    o.order_id,
    c.customer_id,
    c.customer_city,
    c.customer_state,
    o.order_estimated_delivery_date,
    o.order_delivered_customer_date,
    (o.order_delivered_customer_date::date - o.order_estimated_delivery_date::date) AS dias_de_atraso
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date > o.order_estimated_delivery_date
ORDER BY dias_de_atraso DESC;

-- 3. Pedidos e suas formas de pagamento, incluindo o número de parcelas
--    utilizado — a ordenação decrescente já traz à frente os pedidos
--    pagos em mais de uma parcela.

SELECT
    o.order_id,
    o.order_status,
    op.payment_type,
    op.payment_installments,
    op.payment_value
FROM olist_orders_dataset o
JOIN olist_order_payments_dataset op
    ON o.order_id = op.order_id
ORDER BY op.payment_installments DESC;


-- 4. Produtos com a categoria traduzida; produtos cuja categoria não tem
--    tradução cadastrada aparecem com NULL em vez de serem descartados
--    (LEFT JOIN preserva todos os produtos).

SELECT
    p.product_id,
    p.product_category_name,
    t.product_category_name_english
FROM olist_products_dataset p
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name;


-- 5. Pedidos em que o cliente e o vendedor estão no mesmo estado
--    (possível indicativo de frete mais rápido/barato e menor distância logística).

SELECT DISTINCT
    o.order_id,
    c.customer_state,
    s.seller_state
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
JOIN olist_order_items_dataset oi
    ON o.order_id = oi.order_id
JOIN olist_sellers_dataset s
    ON oi.seller_id = s.seller_id
WHERE c.customer_state = s.seller_state;

/*
 esse iten 5 foi um dos mais dificeis até o o momento, pois em uma primeira leitura parece facil, mas ao montar a estrutura ficou
 um pouco complexo, dpeois com alguns auxílios eu consegui simplificar e obter o resultado correto
*/