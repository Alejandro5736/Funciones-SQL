SELECT
    -- ID Producto
    p.codproducto AS "ID Producto",
    -- Descripción
    p.descripcion AS "Descripción",
    -- Valor de compra en dólares (manejo de nulos)
    NVL(TO_CHAR(p.valorcompradolar), 'Sin registro') AS "Valor Compra USD",
    -- Conversión a pesos (usando variable de sustitución)
    TO_CHAR(p.valorcompradolar * &TIPOCAMBIO_DOLAR, 'FM9G999G990') AS "Valor Compra CLP",
    -- Stock Total (manejo de nulos para la visualización)
    NVL(TO_CHAR(p.totalstock), '0') AS "Stock Total",
    -- Valor Unitario
    p.vunitario AS "Valor Unitario",
    -- Cálculo de Descuento (10% si totalstock > 80)
    CASE
        WHEN p.totalstock > 80 THEN
            p.vunitario * 0.10
        ELSE
            0
    END AS "Descto Aplicado",
    -- Cálculo de Valor Final con Descuento
    CASE
        WHEN p.totalstock > 80 THEN
            p.vunitario * 0.90
        ELSE
            p.vunitario
    END AS "Valor Final",
    -- Generación de Alertas de Stock
    CASE
        WHEN p.totalstock IS NULL THEN
            '1. Sin datos'
        WHEN p.totalstock < &UMBRAL_BAJO THEN
            '2. ¡ALERTA stock muy bajo!'
        WHEN p.totalstock BETWEEN &UMBRAL_BAJO AND &UMBRAL_ALTO THEN
            '3. ¡Reabastecer pronto!'
        WHEN p.totalstock > &UMBRAL_ALTO THEN
            '4. OK'
        ELSE
            'Error de umbral' -- Caso de seguridad, aunque las condiciones cubren todos los rangos.
    END AS "Alerta Stock"
FROM
    producto p
-- Restricción de datos: Descripción contiene 'ZAPATO' y Procedencia es 'I'
WHERE
    UPPER(p.descripcion) LIKE '%ZAPATO%'
    AND p.procedencia = 'I'
-- Ordenamiento de datos: Descendente por ID Producto
ORDER BY
    "ID Producto" DESC;6