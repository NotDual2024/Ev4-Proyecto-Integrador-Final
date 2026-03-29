USE RRHH_DW;

DROP PROCEDURE IF EXISTS sp_Poblar_DimFecha;

DELIMITER $$

CREATE PROCEDURE sp_Poblar_DimFecha (
    IN p_FechaInicio DATE,
    IN p_FechaFin    DATE
)
BEGIN
    DECLARE v_Fecha      DATE;
    DECLARE v_TotalDias  INT;
    DECLARE v_Insertados INT DEFAULT 0;
    -- Validacion de parametros
    IF p_FechaInicio IS NULL OR p_FechaFin IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Las fechas de inicio y fin no pueden ser NULL.';
    END IF;
    IF p_FechaFin < p_FechaInicio THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La fecha fin debe ser >= fecha inicio.';
    END IF;
    SET v_TotalDias = DATEDIFF(p_FechaFin, p_FechaInicio) + 1;

    -- Tabla temporal auxiliar con secuencia numerica
    DROP TEMPORARY TABLE IF EXISTS tmp_seq_fecha;
    CREATE TEMPORARY TABLE tmp_seq_fecha (n INT PRIMARY KEY);

    SET @i = 0;
    WHILE @i < v_TotalDias DO
        INSERT IGNORE INTO tmp_seq_fecha (n) VALUES (@i);
        SET @i = @i + 1;
    END WHILE;

    -- Insercion masiva
    INSERT IGNORE INTO DimFecha
    (FechaKey, FechaCompleta, Anio, Semestre, Trimestre,
     Mes, NombreMes, Dia, NombreDiaSemana)
    SELECT
        CAST(DATE_FORMAT(DATE_ADD(p_FechaInicio, INTERVAL n DAY), '%Y%m%d') AS UNSIGNED)
            AS FechaKey,
        DATE_ADD(p_FechaInicio, INTERVAL n DAY)
            AS FechaCompleta,
        YEAR(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS Anio,
        CASE
            WHEN MONTH(DATE_ADD(p_FechaInicio, INTERVAL n DAY)) <= 6 THEN 1
            ELSE 2
        END AS Semestre,
        QUARTER(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS Trimestre,
        MONTH(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS Mes,
        MONTHNAME(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS NombreMes,
        DAY(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS Dia,
        DAYNAME(DATE_ADD(p_FechaInicio, INTERVAL n DAY))
            AS NombreDiaSemana
    FROM tmp_seq_fecha
    WHERE DATE_ADD(p_FechaInicio, INTERVAL n DAY) <= p_FechaFin;

    SET v_Insertados = ROW_COUNT();

    DROP TEMPORARY TABLE IF EXISTS tmp_seq_fecha;

    -- Resultado informativo
    SELECT
        v_Insertados        AS FilasInsertadas,
        p_FechaInicio       AS FechaInicio,
        p_FechaFin          AS FechaFin,
        v_TotalDias         AS DiasEnRango,
        (SELECT COUNT(*) FROM DimFecha) AS TotalDimFecha;

END$$

DELIMITER ;

/* Ejemplo de Uso */
CALL sp_Poblar_DimFecha('2023-01-01', '2025-12-31');
