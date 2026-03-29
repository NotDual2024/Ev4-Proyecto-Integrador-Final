USE RRHH_DW;

DROP PROCEDURE IF EXISTS sp_Cargar_FactAusencias;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_FactAusencias ()
BEGIN
    DECLARE v_Antes  BIGINT;
    DECLARE v_Despues BIGINT;

    SELECT COUNT(*) INTO v_Antes FROM FactAusencias;

    -- Limpieza y recarga completa (full refresh)
    TRUNCATE TABLE FactAusencias;

    INSERT INTO FactAusencias
    (FechaKey, EmpleadoKey, OficinaKey, DepartamentoKey, TipoAusenciaKey,
     CantidadAusencias, DiasAusencia, JustificadaFlag)
    SELECT
        CAST(DATE_FORMAT(a.FechaInicio, '%Y%m%d') AS UNSIGNED) AS FechaKey,
        de.EmpleadoKey,
        dof.OficinaKey,
        dd.DepartamentoKey,
        dta.TipoAusenciaKey,
        1                    AS CantidadAusencias,
        a.DiasTotales        AS DiasAusencia,
        a.Justificada        AS JustificadaFlag
    FROM RRHH_OLTP.Ausencias a
    JOIN RRHH_OLTP.Empleados e     ON a.EmpleadoID = e.EmpleadoID
    JOIN DimEmpleado de             ON de.EmpleadoID_OLTP = e.EmpleadoID
    JOIN DimOficina dof             ON dof.OficinaID_OLTP = e.OficinaID
    JOIN DimDepartamento dd         ON dd.DepartamentoID_OLTP = e.DepartamentoID
    JOIN DimTipoAusencia dta        ON dta.TipoAusencia = a.TipoAusencia
    JOIN DimFecha df                ON df.FechaKey = CAST(DATE_FORMAT(a.FechaInicio, '%Y%m%d') AS UNSIGNED);

    SELECT COUNT(*) INTO v_Despues FROM FactAusencias;

    SELECT 'FactAusencias' AS Tabla,
           v_Antes         AS RegistrosAntes,
           v_Despues       AS RegistrosDespues;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_FactEvaluaciones;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_FactEvaluaciones ()
BEGIN
    DECLARE v_Antes  BIGINT;
    DECLARE v_Despues BIGINT;

    SELECT COUNT(*) INTO v_Antes FROM FactEvaluaciones;

    TRUNCATE TABLE FactEvaluaciones;

    INSERT INTO FactEvaluaciones
    (FechaKey, EmpleadoKey, EvaluadorEmpleadoKey, OficinaKey, DepartamentoKey, PuestoKey,
     Calificacion, CantidadEvaluaciones)
    SELECT
        CAST(DATE_FORMAT(ev.FechaEvaluacion, '%Y%m%d') AS UNSIGNED) AS FechaKey,
        de.EmpleadoKey,
        dev.EmpleadoKey             AS EvaluadorEmpleadoKey,
        dof.OficinaKey,
        dd.DepartamentoKey,
        dp.PuestoKey,
        ev.Calificacion,
        1                           AS CantidadEvaluaciones
    FROM RRHH_OLTP.EvaluacionesDesempeno ev
    JOIN RRHH_OLTP.Empleados e     ON ev.EmpleadoEvaluadoID = e.EmpleadoID
    JOIN DimEmpleado de             ON de.EmpleadoID_OLTP = e.EmpleadoID
    JOIN DimEmpleado dev            ON dev.EmpleadoID_OLTP = ev.EvaluadorID
    JOIN DimOficina dof             ON dof.OficinaID_OLTP = e.OficinaID
    JOIN DimDepartamento dd         ON dd.DepartamentoID_OLTP = e.DepartamentoID
    JOIN DimPuesto dp               ON dp.PuestoID_OLTP = e.PuestoID
    JOIN DimFecha df                ON df.FechaKey = CAST(DATE_FORMAT(ev.FechaEvaluacion, '%Y%m%d') AS UNSIGNED);

    SELECT COUNT(*) INTO v_Despues FROM FactEvaluaciones;

    SELECT 'FactEvaluaciones' AS Tabla,
           v_Antes            AS RegistrosAntes,
           v_Despues          AS RegistrosDespues;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_FactCapacitaciones;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_FactCapacitaciones ()
BEGIN
    DECLARE v_Antes  BIGINT;
    DECLARE v_Despues BIGINT;

    SELECT COUNT(*) INTO v_Antes FROM FactCapacitaciones;

    TRUNCATE TABLE FactCapacitaciones;

    INSERT INTO FactCapacitaciones
    (FechaKey, EmpleadoKey, CapacitacionKey, OficinaKey, DepartamentoKey, PuestoKey,
     Estado, CalificacionObtenida, CantidadAsignaciones, CostoCapacitacion)
    SELECT
        CAST(DATE_FORMAT(IFNULL(ec.FechaCompletado, c.FechaInicio), '%Y%m%d') AS UNSIGNED) AS FechaKey,
        de.EmpleadoKey,
        dc.CapacitacionKey,
        dof.OficinaKey,
        dd.DepartamentoKey,
        dp.PuestoKey,
        ec.Estado,
        ec.CalificacionObtenida,
        1             AS CantidadAsignaciones,
        c.Costo       AS CostoCapacitacion
    FROM RRHH_OLTP.EmpleadosCapacitaciones ec
    JOIN RRHH_OLTP.Empleados e         ON ec.EmpleadoID = e.EmpleadoID
    JOIN RRHH_OLTP.Capacitaciones c    ON ec.CapacitacionID = c.CapacitacionID
    JOIN DimEmpleado de                 ON de.EmpleadoID_OLTP = e.EmpleadoID
    JOIN DimCapacitacion dc             ON dc.CapacitacionID_OLTP = c.CapacitacionID
    JOIN DimOficina dof                 ON dof.OficinaID_OLTP = e.OficinaID
    JOIN DimDepartamento dd             ON dd.DepartamentoID_OLTP = e.DepartamentoID
    JOIN DimPuesto dp                   ON dp.PuestoID_OLTP = e.PuestoID
    JOIN DimFecha df                    ON df.FechaKey = CAST(DATE_FORMAT(IFNULL(ec.FechaCompletado, c.FechaInicio), '%Y%m%d') AS UNSIGNED);

    SELECT COUNT(*) INTO v_Despues FROM FactCapacitaciones;

    SELECT 'FactCapacitaciones' AS Tabla,
           v_Antes              AS RegistrosAntes,
           v_Despues            AS RegistrosDespues;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_FactNomina;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_FactNomina ()
BEGIN
    DECLARE v_Antes  BIGINT;
    DECLARE v_Despues BIGINT;

    SELECT COUNT(*) INTO v_Antes FROM FactNomina;

    TRUNCATE TABLE FactNomina;

    INSERT INTO FactNomina
    (FechaKey, EmpleadoKey, OficinaKey, DepartamentoKey, PuestoKey,
     SalarioMensual, Headcount, ActivoFlag)
    SELECT
        df.FechaKey,
        de.EmpleadoKey,
        dof.OficinaKey,
        dd.DepartamentoKey,
        dp.PuestoKey,
        e.SalarioActual    AS SalarioMensual,
        1                  AS Headcount,
        e.Activo           AS ActivoFlag
    FROM RRHH_OLTP.Empleados e
    JOIN DimEmpleado de             ON de.EmpleadoID_OLTP = e.EmpleadoID
    JOIN DimOficina dof             ON dof.OficinaID_OLTP = e.OficinaID
    JOIN DimDepartamento dd         ON dd.DepartamentoID_OLTP = e.DepartamentoID
    JOIN DimPuesto dp               ON dp.PuestoID_OLTP = e.PuestoID
    JOIN DimFecha df                ON df.Dia = 1
                                   AND df.FechaCompleta >= DATE_FORMAT(e.FechaContratacion, '%Y-%m-01')
                                   AND df.FechaCompleta <= CURDATE();

    SELECT COUNT(*) INTO v_Despues FROM FactNomina;

    SELECT 'FactNomina' AS Tabla,
           v_Antes      AS RegistrosAntes,
           v_Despues    AS RegistrosDespues;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_Todos_Hechos;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_Todos_Hechos ()
BEGIN
    SET FOREIGN_KEY_CHECKS = 0;

    CALL sp_Cargar_FactAusencias();
    CALL sp_Cargar_FactEvaluaciones();
    CALL sp_Cargar_FactCapacitaciones();
    CALL sp_Cargar_FactNomina();

    SET FOREIGN_KEY_CHECKS = 1;

    SELECT '✓ Las 4 tablas de hechos fueron cargadas correctamente.' AS Estado;
END$$

DELIMITER ;

/* Ejecucion */
CALL sp_Cargar_Todos_Hechos();
