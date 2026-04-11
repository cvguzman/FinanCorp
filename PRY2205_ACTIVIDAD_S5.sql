-- CASO 1 Listado Clientes

SELECT
    TO_CHAR(cl.numrun, '99G999G999') || '-' || cl.dvrun AS "RUT Cliente",
    INITCAP(pnombre || ' ' || appaterno) AS "Nombre Cliente",
    UPPER(p.nombre_prof_ofic) AS "Profesión Cliente",
    TO_CHAR(cl.fecha_inscripcion, 'DD-MM-YYYY') AS "Fecha de Inscripción",
    cl.direccion AS "Dirección Cliente"
FROM cliente cl
INNER JOIN profesion_oficio p
    ON cl.cod_prof_ofic = p.cod_prof_ofic
WHERE cod_tipo_cliente = 10
    AND cl.cod_prof_ofic IN (13, 18)
    AND EXTRACT(YEAR FROM cl.fecha_inscripcion) > (
                                                     SELECT 
                                                        ROUND(AVG(EXTRACT(YEAR FROM fecha_inscripcion)))
                                                     FROM cliente
                                                     )
ORDER BY "RUT Cliente" ASC;

-- CASO 2 Aumento de crédito

DROP TABLE clientes_cupos_compra;

CREATE TABLE clientes_cupos_compra AS
    SELECT 
    CONCAT(CONCAT(c.numrun, '-'), c.dvrun) AS RUT_CLIENTE
    ,FLOOR(MONTHS_BETWEEN(SYSDATE, c.fecha_nacimiento) / 12) AS EDAD
    ,TO_CHAR(tc.cupo_disp_compra, '$999G999G999') AS CUPO_DISPONIBLE_COMPRA
    ,UPPER(tp.nombre_tipo_cliente) AS TIPO_CLIENTE
    FROM cliente c
    INNER JOIN tarjeta_cliente tc ON c.numrun=tc.numrun
    INNER JOIN tipo_cliente tp ON c.cod_tipo_cliente=tp.cod_tipo_cliente
    WHERE tc.cupo_disp_compra >= (
                                SELECT MAX(tj.cupo_disp_compra)
                                FROM tarjeta_cliente tj
                                WHERE EXTRACT(YEAR FROM tj.fecha_solic_tarjeta) = EXTRACT(YEAR FROM SYSDATE) - 1
                                )
    ORDER BY edad ASC;

-- LLAMADA DE TABLA CREADA CON LOS DATOS

SELECT * FROM clientes_cupos_compra;