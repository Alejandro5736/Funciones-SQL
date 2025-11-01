SELECT
    -- RUTCliente: Invertir el RUT y rellenar con '*' a la izquierda hasta 11 caracteres.
    LPAD(REVERSE(c.rutcliente), 11, '*') AS "RUT Cliente",
    -- Nombre Cliente
    c.nombre AS "Nombre Cliente",
    -- Fono Contacto: Manejar nulos.
    NVL(TO_CHAR(c.telefono), 'Sin teléfono') AS "Fono Contacto",
    -- Comuna: Manejar nulos. Mostramos 'Sin comuna' si el CODCOMUNA es nulo.
    NVL(TO_CHAR(c.codcomuna), 'Sin comuna') AS "Comuna",
    -- Correo: Manejar nulos.
    NVL(c.mail, 'Correo no registrado') AS "Correo",
    -- Dominio: Extraer el dominio del correo (parte después del '@'). Manejamos el caso "Correo no registrado".
    CASE
        WHEN c.mail IS NULL THEN 'N/A' -- Si el mail es nulo, no hay dominio.
        ELSE SUBSTR(c.mail, INSTR(c.mail, '@') + 1)
    END AS "Dominio",
    -- Categoría Crédito y Valor
    CASE
        -- Bueno: Si el saldo es menor al 50% del crédito.
        WHEN (c.saldo / c.credito) < 0.5 THEN
            'Bueno - Dif: ' || TO_CHAR((c.credito - c.saldo), 'FM9G999G990')
        -- Regular: Si el saldo está entre 50% y 80% del crédito.
        WHEN (c.saldo / c.credito) >= 0.5 AND (c.saldo / c.credito) <= 0.8 THEN
            'Regular - Saldo: ' || TO_CHAR(c.saldo, 'FM9G999G990')
        -- Crítico: Si el saldo es mayor al 80% del crédito.
        WHEN (c.saldo / c.credito) > 0.8 THEN
            'Crítico'
        ELSE
            'Indefinido' -- Para cualquier otro caso (aunque con la restricción no debería haber).
    END AS "Categorización Crédito"
FROM
    cliente c
-- Restricción de datos: Estado 'A' y crédito mayor a 0
WHERE
    c.estado = 'A'
    AND c.credito > 0
-- Ordenamiento de datos: Ascendente por nombre de cliente
ORDER BY
    "Nombre Cliente" ASC;