# 💳 Fintech Transaction & Customer Analytics (SQL + PostgreSQL + Power BI)

## 📌 Resumen del Proyecto
Análisis integral (*End-to-End*) del ecosistema transaccional de una plataforma financiera digital regional (Argentina, México, Colombia y Chile). El objetivo es transformar 10.000 registros operativos de 1.000 clientes en indicadores accionables para las áreas de **Producto, Finanzas y Riesgo**.

![Dashboard Ejecutivo](dashboard_fintech.png)

---

## 🛠️ Stack Tecnológico
* **Base de Datos:** PostgreSQL 19 (Modelado relacional, integridad referencial, generación de datos sintéticos con `generate_series` y `CROSS JOIN LATERAL`).
* **Análisis SQL:** Joins, agregaciones condicionales (`FILTER`), truncado temporal (`DATE_TRUNC`), CTEs (`WITH`) y Window Functions (`ROW_NUMBER`, `LAG`, `DENSE_RANK`).
* **Visualización & BI:** Power BI Desktop (Esquema Estrella, medidas DAX explícitas con `CALCULATE` y `DIVIDE`).

---

## 📊 Hallazgos Clave del Negocio (Key Insights)
1. **Salud Financiera & Take Rate:** Se procesaron **10.000 operaciones** con una tasa de aprobación del **85,66%**, alcanzando un TPV (Total Payment Volume) aprobado de **$2,23 millones** y **$35,36 mil** en ingresos por comisiones (*Take Rate* neto del **1,59%**).
2. **Dominio Móvil y Estabilidad de Riesgo:** La **Mobile App** concentra cerca del 65% del volumen operativo y **$22,77 mil** en comisiones, manteniendo una tasa de rechazo controlada (~8,95%), homogénea respecto al Portal Web (9,47%) y API/QR (8,56%).
3. **Motor de Volumen vs. Oportunidad de Rentabilidad (ARPU):** **Argentina (segmento Retail)** lidera la facturación total con **$11,22 mil** en comisiones (327 clientes activos). Sin embargo, el análisis por usuario revela que **Chile (segmento Business)** posee el **ARPU más alto de la plataforma ($52,61/usuario)**, representando una oportunidad clara de expansión B2B.
4. **Estacionalidad:** El volumen procesado muestra picos marcados entre **junio y julio** (superando los $200 mil mensuales) y un segundo impulso en **octubre**.

---

## 📂 Estructura del Repositorio
* `02_business_analysis.sql`: Consultas SQL comentadas respondiendo preguntas de negocio, retención y rankings.
* `Portfolio_Fintech_Analytics.pbix`: Archivo fuente del modelo de datos, medidas DAX y reporte en Power BI Desktop.
* `dashboard_fintech.png`: Vista final del reporte interactivo en Power BI.
