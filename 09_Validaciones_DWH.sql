USE RRHH_DW;

/* Conteo general de todas las tablas del DW */
SELECT 'V01 - Conteo general' AS Validacion;

SELECT 'DimFecha'            AS Tabla, COUNT(*) AS Registros FROM DimFecha
UNION ALL SELECT 'DimOficina',        COUNT(*) FROM DimOficina
UNION ALL SELECT 'DimDepartamento',   COUNT(*) FROM DimDepartamento
UNION ALL SELECT 'DimPuesto',         COUNT(*) FROM DimPuesto
UNION ALL SELECT 'DimEmpleado',       COUNT(*) FROM DimEmpleado
UNION ALL SELECT 'DimTipoAusencia',   COUNT(*) FROM DimTipoAusencia
UNION ALL SELECT 'DimCapacitacion',   COUNT(*) FROM DimCapacitacion
UNION ALL SELECT 'FactAusencias',     COUNT(*) FROM FactAusencias
UNION ALL SELECT 'FactEvaluaciones',  COUNT(*) FROM FactEvaluaciones
UNION ALL SELECT 'FactCapacitaciones',COUNT(*) FROM FactCapacitaciones
UNION ALL SELECT 'FactNomina',        COUNT(*) FROM FactNomina;

/* Integridad referencial: FechaKey en hechos existe */

SELECT 'V02 - FK FechaKey huérfanas en FactAusencias' AS Validacion;

SELECT COUNT(*) AS FK_Huerfanas
FROM FactAusencias fa
LEFT JOIN DimFecha df ON fa.FechaKey = df.FechaKey
WHERE df.FechaKey IS NULL;

SELECT 'V02 - FK FechaKey huérfanas en FactEvaluaciones' AS Validacion;

SELECT COUNT(*) AS FK_Huerfanas
FROM FactEvaluaciones fe
LEFT JOIN DimFecha df ON fe.FechaKey = df.FechaKey
WHERE df.FechaKey IS NULL;

SELECT 'V02 - FK FechaKey huérfanas en FactCapacitaciones' AS Validacion;

SELECT COUNT(*) AS FK_Huerfanas
FROM FactCapacitaciones fc
LEFT JOIN DimFecha df ON fc.FechaKey = df.FechaKey
WHERE df.FechaKey IS NULL;

SELECT 'V02 - FK FechaKey huérfanas en FactNomina' AS Validacion;

SELECT COUNT(*) AS FK_Huerfanas
FROM FactNomina fn
LEFT JOIN DimFecha df ON fn.FechaKey = df.FechaKey
WHERE df.FechaKey IS NULL;

/* Integridad referencial: EmpleadoKey en hechos existe en DimEmpleado */

SELECT 'V03 - FK EmpleadoKey huérfanas' AS Validacion;

SELECT 'FactAusencias' AS Tabla, COUNT(*) AS FK_Huerfanas
FROM FactAusencias fa
LEFT JOIN DimEmpleado de ON fa.EmpleadoKey = de.EmpleadoKey
WHERE de.EmpleadoKey IS NULL
UNION ALL
SELECT 'FactEvaluaciones', COUNT(*)
FROM FactEvaluaciones fe
LEFT JOIN DimEmpleado de ON fe.EmpleadoKey = de.EmpleadoKey
WHERE de.EmpleadoKey IS NULL
UNION ALL
SELECT 'FactCapacitaciones', COUNT(*)
FROM FactCapacitaciones fc
LEFT JOIN DimEmpleado de ON fc.EmpleadoKey = de.EmpleadoKey
WHERE de.EmpleadoKey IS NULL
UNION ALL
SELECT 'FactNomina', COUNT(*)
FROM FactNomina fn
LEFT JOIN DimEmpleado de ON fn.EmpleadoKey = de.EmpleadoKey
WHERE de.EmpleadoKey IS NULL;

/* Completitud OLTP vs DW: empleados cargados */
SELECT 'V04 - Completitud Empleados OLTP vs DW' AS Validacion;

SELECT
    (SELECT COUNT(*) FROM RRHH_OLTP.Empleados)  AS Empleados_OLTP,
    (SELECT COUNT(*) FROM DimEmpleado)           AS Empleados_DW,
    (SELECT COUNT(*) FROM RRHH_OLTP.Empleados) -
    (SELECT COUNT(*) FROM DimEmpleado)           AS Diferencia;

/* Completitud OLTP vs DW: ausencias cargadas */
SELECT 'V05 - Completitud Ausencias OLTP vs DW' AS Validacion;

SELECT
    (SELECT COUNT(*) FROM RRHH_OLTP.Ausencias)   AS Ausencias_OLTP,
    (SELECT COUNT(*) FROM FactAusencias)          AS Ausencias_DW,
    (SELECT COUNT(*) FROM RRHH_OLTP.Ausencias) -
    (SELECT COUNT(*) FROM FactAusencias)          AS Diferencia;

/* Completitud OLTP vs DW: evaluaciones cargadas */
SELECT 'V06 - Completitud Evaluaciones OLTP vs DW' AS Validacion;

SELECT
    (SELECT COUNT(*) FROM RRHH_OLTP.EvaluacionesDesempeno)  AS Evaluaciones_OLTP,
    (SELECT COUNT(*) FROM FactEvaluaciones)                 AS Evaluaciones_DW,
    (SELECT COUNT(*) FROM RRHH_OLTP.EvaluacionesDesempeno) -
    (SELECT COUNT(*) FROM FactEvaluaciones)                 AS Diferencia;

/* Completitud OLTP vs DW: capacitaciones cargadas */
SELECT 'V07 - Completitud EmpleadosCapacitaciones OLTP vs DW' AS Validacion;

SELECT
    (SELECT COUNT(*) FROM RRHH_OLTP.EmpleadosCapacitaciones)  AS EmpCap_OLTP,
    (SELECT COUNT(*) FROM FactCapacitaciones)                 AS EmpCap_DW,
    (SELECT COUNT(*) FROM RRHH_OLTP.EmpleadosCapacitaciones) -
    (SELECT COUNT(*) FROM FactCapacitaciones)                 AS Diferencia;

/* Rango valido de calificaciones en evaluaciones */
SELECT 'V08 - Calificaciones fuera de rango [1.0, 5.0]' AS Validacion;

SELECT COUNT(*) AS Fuera_De_Rango
FROM FactEvaluaciones
WHERE Calificacion < 1.0 OR Calificacion > 5.0;

/* Valores nulos en metricas clave */
SELECT 'V09 - Nulos en métricas clave' AS Validacion;

SELECT 'FactAusencias.DiasAusencia'    AS Metrica, COUNT(*) AS Nulos
FROM FactAusencias WHERE DiasAusencia IS NULL
UNION ALL
SELECT 'FactEvaluaciones.Calificacion', COUNT(*)
FROM FactEvaluaciones WHERE Calificacion IS NULL
UNION ALL
SELECT 'FactCapacitaciones.CostoCapacitacion', COUNT(*)
FROM FactCapacitaciones WHERE CostoCapacitacion IS NULL
UNION ALL
SELECT 'FactNomina.SalarioMensual', COUNT(*)
FROM FactNomina WHERE SalarioMensual IS NULL;

/* Verificar continuidad entre la fecha minima y maxima */
SELECT 'V10 - Continuidad DimFecha (días esperados vs reales)' AS Validacion;

SELECT
    MIN(FechaCompleta)  AS FechaMin,
    MAX(FechaCompleta)  AS FechaMax,
    DATEDIFF(MAX(FechaCompleta), MIN(FechaCompleta)) + 1 AS DiasEsperados,
    COUNT(*)            AS DiasReales,
    DATEDIFF(MAX(FechaCompleta), MIN(FechaCompleta)) + 1 - COUNT(*) AS Huecos
FROM DimFecha;

/* Duplicados: verificar que no haya registros duplicados en las tablas de hechos por clave natural */
SELECT 'V11 - Duplicados FactAusencias (FechaKey+EmpleadoKey+TipoAusenciaKey)' AS Validacion;

SELECT FechaKey, EmpleadoKey, TipoAusenciaKey, COUNT(*) AS Cantidad
FROM FactAusencias
GROUP BY FechaKey, EmpleadoKey, TipoAusenciaKey
HAVING COUNT(*) > 1
LIMIT 10;

/* Consistencia de salarios en FactNomina (salario debe ser > 0)*/
SELECT 'V12 - Salarios <= 0 en FactNomina' AS Validacion;

SELECT COUNT(*) AS Salarios_Invalidos
FROM FactNomina
WHERE SalarioMensual <= 0;

/* FactNomina: headcount mensual coherente con empleados activos del OLTP */
SELECT 'V13 - Headcount último mes en FactNomina vs Empleados activos OLTP' AS Validacion;

SELECT
    (SELECT COUNT(*)
     FROM FactNomina fn
     JOIN DimFecha df ON fn.FechaKey = df.FechaKey
     WHERE df.FechaCompleta = (SELECT MAX(FechaCompleta) FROM DimFecha WHERE Dia = 1 AND FechaCompleta <= CURDATE())
       AND fn.ActivoFlag = 1)   AS Headcount_DW_UltimoMes,
    (SELECT COUNT(*)
     FROM RRHH_OLTP.Empleados
     WHERE Activo = 1)          AS Empleados_Activos_OLTP;

/* Validacion cruzada de costos: suma de costos de capacitacion en DW vs OLTP */
SELECT 'V14 - Costo total capacitaciones DW vs OLTP' AS Validacion;

SELECT
    (SELECT SUM(CostoCapacitacion) FROM FactCapacitaciones)  AS CostoTotal_DW,
    (SELECT SUM(c.Costo)
     FROM RRHH_OLTP.EmpleadosCapacitaciones ec
     JOIN RRHH_OLTP.Capacitaciones c ON ec.CapacitacionID = c.CapacitacionID) AS CostoTotal_OLTP;
