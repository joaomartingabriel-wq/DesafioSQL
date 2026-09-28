-- 1. Faturamento total (soma dos pagamentos) por estado do cliente.


SELECT
    c.customer_state,
    SUM(op.payment_value) AS faturamento_total
FROM olist_orders_dataset o
JOIN olist_customers_dataset c
    ON o.customer_id = c.customer_id
JOIN olist_order_payments_dataset op
    ON o.order_id = op.order_id
GROUP BY c.customer_state
ORDER BY faturamento_total DESC;

-- 2. Top 10 vendedores por faturamento, considerando o valor dos itens vendidos

SELECT
    oi.seller_id,
    SUM(oi.price) AS faturamento_total
FROM olist_order_items_dataset oi
GROUP BY oi.seller_id
ORDER BY faturamento_total DESC
LIMIT 10;

-- 3. Ticket médio (valor médio por item vendido) por categoria de produto.

SELECT
    p.product_category_name,
    AVG(oi.price) AS ticket_medio
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY ticket_medio DESC;

-- 4. Vendedores com nota média de avaliação abaixo de 3.
-- OBS: esta questão eu não consegui testar, pois tive problema na importação da tabela de reviews. 
   
SELECT
    oi.seller_id,
    AVG(r.review_score) AS nota_media
FROM olist_order_items_dataset oi
JOIN olist_order_reviews_dataset r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id
HAVING AVG(r.review_score) < 3
ORDER BY nota_media ASC;

-- 5. Quantidade de pedidos (distintos) por forma de pagamento.

SELECT
    payment_type,
    COUNT(DISTINCT order_id) AS quantidade_pedidos
FROM olist_order_payments_dataset
GROUP BY payment_type
ORDER BY quantidade_pedidos DESC;


-- 6. Peso médio (em gramas) dos produtos por categoria.
SELECT
    product_category_name,
    AVG(product_weight_g) AS peso_medio_g
FROM olist_products_dataset
GROUP BY product_category_name
ORDER BY peso_medio_g DESC;

-- 7. Número médio de parcelas (payment_installments) por categoria de produto.
--    OBS: o parcelamento é definido por pedido, não por item; um pedido com
--    itens de mais de uma categoria contribui para cada categoria.

SELECT
    p.product_category_name,
    AVG(op.payment_installments) AS media_parcelas
FROM olist_order_items_dataset oi
JOIN olist_products_dataset p
    ON oi.product_id = p.product_id
JOIN olist_order_payments_dataset op
    ON oi.order_id = op.order_id
GROUP BY p.product_category_name
ORDER BY media_parcelas DESC;


