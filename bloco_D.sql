-- 1. Clientes cujo gasto total está acima da média geral de gasto por cliente.

--    OBS: testei por customer_unique_id, e não por customer_id 
--    Olist, customer_id é gerado por pedido (cada compra ganha um customer_id
--    novo), enquanto customer_unique_id identifica a mesma pessoa em compras
--    diferentes.


SELECT
    c.customer_unique_id,
    SUM(op.payment_value) AS gasto_total
FROM olist_customers_dataset c
JOIN olist_orders_dataset o
    ON c.customer_id = o.customer_id
JOIN olist_order_payments_dataset op
    ON o.order_id = op.order_id
GROUP BY c.customer_unique_id
HAVING SUM(op.payment_value) > (
    SELECT AVG(gasto_por_cliente.gasto_total)
    FROM (
        SELECT SUM(op2.payment_value) AS gasto_total
        FROM olist_customers_dataset c2
        JOIN olist_orders_dataset o2
            ON c2.customer_id = o2.customer_id
        JOIN olist_order_payments_dataset op2
            ON o2.order_id = op2.order_id
        GROUP BY c2.customer_unique_id
    ) AS gasto_por_cliente
)
ORDER BY gasto_total DESC;

-- 2. Produtos que nunca receberam avaliação.

-- OBS não consegui testar devido ao problema na importação da tabela de review

SELECT
    p.product_id,
    p.product_category_name
FROM olist_products_dataset p
WHERE NOT EXISTS (
    SELECT 1
    FROM olist_order_items_dataset oi
    JOIN olist_order_reviews_dataset r
        ON oi.order_id = r.order_id
    WHERE oi.product_id = p.product_id
);


-- 3. Vendedores que venderam produtos de mais de 5 categorias diferentes.

SELECT *
FROM (
    SELECT
        oi.seller_id,
        COUNT(DISTINCT p.product_category_name) AS qtd_categorias
    FROM olist_order_items_dataset oi
    JOIN olist_products_dataset p
        ON oi.product_id = p.product_id
    GROUP BY oi.seller_id
) AS vendedores_categorias
WHERE qtd_categorias > 5
ORDER BY qtd_categorias DESC;



-- 4. Pedidos cujo frete total é maior que o valor total dos itens do
--   

SELECT
    oi.order_id,
    SUM(oi.freight_value) AS frete_total,
    (SELECT SUM(oi2.price)
     FROM olist_order_items_dataset oi2
     WHERE oi2.order_id = oi.order_id) AS valor_itens_total
FROM olist_order_items_dataset oi
GROUP BY oi.order_id
HAVING SUM(oi.freight_value) > (
    SELECT SUM(oi3.price)
    FROM olist_order_items_dataset oi3
    WHERE oi3.order_id = oi.order_id
    
    /* essse aqui foi um dos mais difíceis também de fazer, foi um dos que mais tomou tempo, pesquisa e tentativas
     * até que a lógica e o mecanismo de consulta funcionasse */
     */
)
ORDER BY frete_total DESC;