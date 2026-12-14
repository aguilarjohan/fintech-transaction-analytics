-- ============================================================================
-- PROYECTO: Fintech Transaction & Customer Analytics
-- MOTOR: PostgreSQL
-- DESCRIPCIÓN: Consultas analíticas de negocio, canales, estacionalidad,
--              rentabilidad por segmento (ARPU), retención y rankings.
-- ============================================================================

-- 1. RESUMEN EJECUTIVO GENERAL (KPIs Globales)
SELECT 
    COUNT(*) AS total_transacciones,
    COUNT(*) FILTER (WHERE status = 'Approved') AS tx_aprobadas,
    ROUND(COUNT(*) FILTER (WHERE status = 'Approved')::NUMERIC / COUNT(*) * 100, 2) AS tasa_aprobacion_pct,
    SUM(amount) FILTER (WHERE status = 'Approved') AS tpv_aprobado,
    SUM(fee) FILTER (WHERE status = 'Approved') AS revenue_comisiones,
    ROUND(
        SUM(fee) FILTER (WHERE status = 'Approved') / 
        NULLIF(SUM(amount) FILTER (WHERE status = 'Approved'), 0) * 100, 
        2
    ) AS take_rate_pct
FROM transactions;


-- 2. DESEMPEÑO Y RIESGO OPERATIVO POR CANAL
SELECT 
    channel,
    COUNT(*) AS total_tx,
    COUNT(*) FILTER (WHERE status = 'Approved') AS aprobadas,
    COUNT(*) FILTER (WHERE status = 'Rejected') AS rechazadas,
    ROUND(COUNT(*) FILTER (WHERE status = 'Rejected')::NUMERIC / COUNT(*) * 100, 2) AS tasa_rechazo_pct,
    SUM(amount) FILTER (WHERE status = 'Approved') AS volumen_aprobado,
    SUM(fee) FILTER (WHERE status = 'Approved') AS ingresos_comisiones
FROM transactions
GROUP BY channel
ORDER BY volumen_aprobado DESC;


-- 3. EVOLUCIÓN MENSUAL DEL NEGOCIO Y TAKE RATE (DATE_TRUNC)
SELECT 
    TO_CHAR(DATE_TRUNC('month', transaction_date), 'YYYY-MM') AS mes,
    COUNT(*) FILTER (WHERE status = 'Approved') AS tx_aprobadas,
    SUM(amount) FILTER (WHERE status = 'Approved') AS tpv_mensual,
    SUM(fee) FILTER (WHERE status = 'Approved') AS revenue_mensual,
    ROUND(
        SUM(fee) FILTER (WHERE status = 'Approved') / 
        NULLIF(SUM(amount) FILTER (WHERE status = 'Approved'), 0) * 100, 
        2
    ) AS take_rate_pct
FROM transactions
GROUP BY DATE_TRUNC('month', transaction_date)
ORDER BY mes ASC;


-- 4. RENTABILIDAD POR PAÍS Y SEGMENTO DE CLIENTE (JOIN + ARPU)
SELECT 
    c.country,
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS clientes_activos,
    COUNT(t.transaction_id) FILTER (WHERE t.status = 'Approved') AS tx_aprobadas,
    SUM(t.amount) FILTER (WHERE t.status = 'Approved') AS tpv_total,
    SUM(t.fee) FILTER (WHERE t.status = 'Approved') AS revenue_total,
    ROUND(
        SUM(t.fee) FILTER (WHERE t.status = 'Approved') / 
        NULLIF(COUNT(DISTINCT c.customer_id), 0), 
        2
    ) AS arpu_comisiones
FROM customers c
JOIN transactions t ON c.customer_id = t.customer_id
GROUP BY c.country, c.customer_segment
ORDER BY revenue_total DESC;


-- 5. ANÁLISIS DE RECURRENCIA Y RETENCIÓN (CTEs + Window Functions: ROW_NUMBER & LAG)
WITH tx_ordenadas AS (
    SELECT 
        customer_id,
        transaction_id,
        transaction_date,
        amount,
        ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY transaction_date ASC) AS nro_operacion,
        LAG(transaction_date) OVER (PARTITION BY customer_id ORDER BY transaction_date ASC) AS fecha_tx_anterior
    FROM transactions
    WHERE status = 'Approved'
),
metricas_cliente AS (
    SELECT 
        customer_id,
        COUNT(*) AS total_operaciones_aprobadas,
        ROUND(AVG(EXTRACT(EPOCH FROM (transaction_date - fecha_tx_anterior)) / 86400)::NUMERIC, 1) AS dias_promedio_entre_tx,
        SUM(amount) AS volumen_acumulado
    FROM tx_ordenadas
    GROUP BY customer_id
)
SELECT 
    CASE 
        WHEN total_operaciones_aprobadas = 1 THEN '1. Unica vez (Sin retencion)'
        WHEN total_operaciones_aprobadas BETWEEN 2 AND 5 THEN '2. Recurrente Bajo (2-5 tx)'
        WHEN total_operaciones_aprobadas BETWEEN 6 AND 10 THEN '3. Recurrente Medio (6-10 tx)'
        ELSE '4. Power User (+10 tx)'
    END AS tier_retencion,
    COUNT(*) AS cantidad_clientes,
    ROUND(COUNT(*)::NUMERIC / SUM(COUNT(*)) OVER () * 100, 2) AS pct_clientes,
    ROUND(AVG(dias_promedio_entre_tx), 1) AS promedio_dias_recompra,
    ROUND(AVG(volumen_acumulado), 2) AS ltv_tpv_promedio
FROM metricas_cliente
GROUP BY 1
ORDER BY 1 ASC;


-- 6. TOP 3 CLIENTES MÁS RENTABLES POR PAÍS (DENSE_RANK)
WITH ranking_clientes AS (
    SELECT 
        c.country,
        c.customer_id,
        c.customer_segment,
        COUNT(t.transaction_id) AS tx_aprobadas,
        SUM(t.fee) AS revenue_generado,
        DENSE_RANK() OVER (
            PARTITION BY c.country 
            ORDER BY SUM(t.fee) DESC
        ) AS puesto_pais
    FROM customers c
    JOIN transactions t ON c.customer_id = t.customer_id
    WHERE t.status = 'Approved'
    GROUP BY c.country, c.customer_id, c.customer_segment
)
SELECT *
FROM ranking_clientes
WHERE puesto_pais <= 3
ORDER BY country ASC, puesto_pais ASC;
