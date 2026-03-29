USE RRHH_DW;

/* Total de dias de ausencia por departamento y año */
SELECT
    dd.NombreDepartamento,
    df.Anio,
    SUM(fa.DiasAusencia)       AS TotalDiasAusencia,
    SUM(fa.CantidadAusencias)  AS TotalAusencias,
    ROUND(SUM(fa.DiasAusencia) / SUM(fa.CantidadAusencias), 1) AS PromDiasPorAusencia
FROM FactAusencias fa
JOIN DimFecha df            ON fa.FechaKey = df.FechaKey
JOIN DimDepartamento dd     ON fa.DepartamentoKey = dd.DepartamentoKey
GROUP BY dd.NombreDepartamento, df.Anio
ORDER BY df.Anio, TotalDiasAusencia DESC;

/* Tasa de ausencias justificadas vs injustificadas por tipo de ausencia */
SELECT
    dta.TipoAusencia,
    SUM(fa.CantidadAusencias)                                        AS TotalAusencias,
    SUM(CASE WHEN fa.JustificadaFlag = 1 THEN 1 ELSE 0 END)         AS Justificadas,
    SUM(CASE WHEN fa.JustificadaFlag = 0 THEN 1 ELSE 0 END)         AS Injustificadas,
    ROUND(SUM(CASE WHEN fa.JustificadaFlag = 1 THEN 1 ELSE 0 END)
          / COUNT(*) * 100, 1)                                       AS PctJustificadas
FROM FactAusencias fa
JOIN DimTipoAusencia dta    ON fa.TipoAusenciaKey = dta.TipoAusenciaKey
GROUP BY dta.TipoAusencia
ORDER BY TotalAusencias DESC;

/* Top 10 empleados con mas dias de ausencia */
SELECT
    de.NombreCompleto,
    dd.NombreDepartamento,
    dof.Ciudad,
    SUM(fa.DiasAusencia)       AS TotalDiasAusencia,
    COUNT(*)                   AS TotalRegistros
FROM FactAusencias fa
JOIN DimEmpleado de         ON fa.EmpleadoKey = de.EmpleadoKey
JOIN DimDepartamento dd     ON fa.DepartamentoKey = dd.DepartamentoKey
JOIN DimOficina dof         ON fa.OficinaKey = dof.OficinaKey
GROUP BY de.NombreCompleto, dd.NombreDepartamento, dof.Ciudad
ORDER BY TotalDiasAusencia DESC
LIMIT 10;

/* Calificacion promedio de evaluaciones por departamento y trimestre*/
SELECT
    dd.NombreDepartamento,
    df.Anio,
    df.Trimestre,
    COUNT(*)                                AS TotalEvaluaciones,
    ROUND(AVG(fe.Calificacion), 2)          AS CalificacionPromedio,
    MIN(fe.Calificacion)                    AS CalificacionMin,
    MAX(fe.Calificacion)                    AS CalificacionMax
FROM FactEvaluaciones fe
JOIN DimFecha df            ON fe.FechaKey = df.FechaKey
JOIN DimDepartamento dd     ON fe.DepartamentoKey = dd.DepartamentoKey
GROUP BY dd.NombreDepartamento, df.Anio, df.Trimestre
ORDER BY df.Anio, df.Trimestre, CalificacionPromedio DESC;

/* Distribucion de calificaciones por nivel salarial */
SELECT
    dp.NivelSalarial,
    COUNT(*)                            AS TotalEvaluaciones,
    ROUND(AVG(fe.Calificacion), 2)      AS CalificacionPromedio,
    ROUND(STDDEV(fe.Calificacion), 2)   AS DesviacionEstandar
FROM FactEvaluaciones fe
JOIN DimPuesto dp   ON fe.PuestoKey = dp.PuestoKey
GROUP BY dp.NivelSalarial
ORDER BY CalificacionPromedio DESC;

/* Comparativo de evaluaciones: empleado vs promedio de su departamento */
SELECT
    de.NombreCompleto,
    dd.NombreDepartamento,
    ROUND(AVG(fe.Calificacion), 2)      AS CalifPromEmpleado,
    dep_avg.CalifPromDepto,
    ROUND(AVG(fe.Calificacion) - dep_avg.CalifPromDepto, 2) AS DiferenciaVsDepto
FROM FactEvaluaciones fe
JOIN DimEmpleado de         ON fe.EmpleadoKey = de.EmpleadoKey
JOIN DimDepartamento dd     ON fe.DepartamentoKey = dd.DepartamentoKey
JOIN (
    SELECT DepartamentoKey, ROUND(AVG(Calificacion), 2) AS CalifPromDepto
    FROM FactEvaluaciones
    GROUP BY DepartamentoKey
) dep_avg ON fe.DepartamentoKey = dep_avg.DepartamentoKey
GROUP BY de.NombreCompleto, dd.NombreDepartamento, dep_avg.CalifPromDepto
ORDER BY DiferenciaVsDepto DESC
LIMIT 15;

/* Inversion total en capacitacion por departamento */
SELECT
    dd.NombreDepartamento,
    COUNT(*)                            AS TotalAsignaciones,
    SUM(fc.CostoCapacitacion)           AS InversionTotal,
    ROUND(AVG(fc.CostoCapacitacion), 2) AS CostoPromedio,
    SUM(CASE WHEN fc.Estado = 'Completada' THEN 1 ELSE 0 END) AS Completadas,
    SUM(CASE WHEN fc.Estado = 'En Curso'   THEN 1 ELSE 0 END) AS EnCurso,
    ROUND(SUM(CASE WHEN fc.Estado = 'Completada' THEN 1 ELSE 0 END)
          / COUNT(*) * 100, 1)          AS PctCompletadas
FROM FactCapacitaciones fc
JOIN DimDepartamento dd ON fc.DepartamentoKey = dd.DepartamentoKey
GROUP BY dd.NombreDepartamento
ORDER BY InversionTotal DESC;

/* Top 5 capacitaciones mas costosas y su tasa de completacion */
SELECT
    dc.NombreCapacitacion,
    dc.Proveedor,
    dc.Costo                            AS CostoUnitario,
    COUNT(*)                            AS TotalAsignados,
    SUM(CASE WHEN fc.Estado = 'Completada' THEN 1 ELSE 0 END) AS Completados,
    ROUND(AVG(CASE WHEN fc.Estado = 'Completada' THEN fc.CalificacionObtenida END), 1)
                                        AS CalifPromedioCompletados
FROM FactCapacitaciones fc
JOIN DimCapacitacion dc ON fc.CapacitacionKey = dc.CapacitacionKey
GROUP BY dc.NombreCapacitacion, dc.Proveedor, dc.Costo
ORDER BY dc.Costo DESC
LIMIT 5;

/* Evolucion mensual del costo de nomina */
SELECT
    df.Anio,
    df.Mes,
    df.NombreMes,
    SUM(fn.Headcount)                   AS Headcount,
    SUM(fn.SalarioMensual)              AS CostoNominaMensual,
    ROUND(SUM(fn.SalarioMensual) / SUM(fn.Headcount), 2) AS SalarioPromedio
FROM FactNomina fn
JOIN DimFecha df ON fn.FechaKey = df.FechaKey
WHERE fn.ActivoFlag = 1
GROUP BY df.Anio, df.Mes, df.NombreMes
ORDER BY df.Anio, df.Mes;

/* Costo de nomina por oficina y departamento */
SELECT
    dof.Ciudad,
    dof.Pais,
    dd.NombreDepartamento,
    SUM(fn.Headcount)                   AS Headcount,
    SUM(fn.SalarioMensual)              AS CostoNomina,
    ROUND(AVG(fn.SalarioMensual), 2)    AS SalarioPromedio
FROM FactNomina fn
JOIN DimFecha df            ON fn.FechaKey = df.FechaKey
JOIN DimOficina dof         ON fn.OficinaKey = dof.OficinaKey
JOIN DimDepartamento dd     ON fn.DepartamentoKey = dd.DepartamentoKey
WHERE df.FechaCompleta = (
    SELECT MAX(FechaCompleta) FROM DimFecha
    WHERE Dia = 1 AND FechaCompleta <= CURDATE()
)
GROUP BY dof.Ciudad, dof.Pais, dd.NombreDepartamento
ORDER BY CostoNomina DESC;

/* Analisis de ausentismo por oficina y semestre */
SELECT
    dof.Region,
    dof.Ciudad,
    df.Anio,
    df.Semestre,
    SUM(fa.DiasAusencia)        AS TotalDiasAusencia,
    COUNT(DISTINCT fa.EmpleadoKey) AS EmpleadosConAusencia
FROM FactAusencias fa
JOIN DimFecha df      ON fa.FechaKey = df.FechaKey
JOIN DimOficina dof   ON fa.OficinaKey = dof.OficinaKey
GROUP BY dof.Region, dof.Ciudad, df.Anio, df.Semestre
ORDER BY df.Anio, df.Semestre, TotalDiasAusencia DESC;

/* Correlacion entre ausencias y calificaciones por empleado */
SELECT
    de.NombreCompleto,
    dd.NombreDepartamento,
    IFNULL(aus.TotalDiasAusencia, 0)    AS TotalDiasAusencia,
    IFNULL(eval.CalifPromedio, 0)       AS CalifPromedio,
    IFNULL(eval.NumEvaluaciones, 0)     AS NumEvaluaciones
FROM DimEmpleado de
JOIN DimDepartamento dd ON dd.DepartamentoID_OLTP = de.DepartamentoID_OLTP
LEFT JOIN (
    SELECT EmpleadoKey, SUM(DiasAusencia) AS TotalDiasAusencia
    FROM FactAusencias
    GROUP BY EmpleadoKey
) aus ON aus.EmpleadoKey = de.EmpleadoKey
LEFT JOIN (
    SELECT EmpleadoKey,
           ROUND(AVG(Calificacion), 2) AS CalifPromedio,
           COUNT(*) AS NumEvaluaciones
    FROM FactEvaluaciones
    GROUP BY EmpleadoKey
) eval ON eval.EmpleadoKey = de.EmpleadoKey
ORDER BY TotalDiasAusencia DESC
LIMIT 20;

/* Retorno de inversión en capacitación: calificación promedio de empleados que completaron capacitaciones vs quienes no */
SELECT
    CASE
        WHEN cap.TotalCapCompletadas > 0 THEN 'Con capacitación completada'
        ELSE 'Sin capacitación completada'
    END AS GrupoCapacitacion,
    COUNT(DISTINCT de.EmpleadoKey)          AS CantidadEmpleados,
    ROUND(AVG(eval.CalifPromedio), 2)       AS CalifEvaluacionPromedio
FROM DimEmpleado de
LEFT JOIN (
    SELECT EmpleadoKey,
           SUM(CASE WHEN Estado = 'Completada' THEN 1 ELSE 0 END) AS TotalCapCompletadas
    FROM FactCapacitaciones
    GROUP BY EmpleadoKey
) cap ON cap.EmpleadoKey = de.EmpleadoKey
LEFT JOIN (
    SELECT EmpleadoKey, AVG(Calificacion) AS CalifPromedio
    FROM FactEvaluaciones
    GROUP BY EmpleadoKey
) eval ON eval.EmpleadoKey = de.EmpleadoKey
WHERE eval.CalifPromedio IS NOT NULL
GROUP BY CASE
    WHEN cap.TotalCapCompletadas > 0 THEN 'Con capacitación completada'
    ELSE 'Sin capacitación completada'
END;

/* Ranking de departamentos por costo per cápita mensual */
SELECT
    dd.NombreDepartamento,
    SUM(fn.Headcount)                   AS Headcount,
    SUM(fn.SalarioMensual)              AS CostoTotal,
    ROUND(SUM(fn.SalarioMensual) / SUM(fn.Headcount), 2) AS CostoPerCapita,
    RANK() OVER (ORDER BY SUM(fn.SalarioMensual) / SUM(fn.Headcount) DESC) AS RankCosto
FROM FactNomina fn
JOIN DimFecha df        ON fn.FechaKey = df.FechaKey
JOIN DimDepartamento dd ON fn.DepartamentoKey = dd.DepartamentoKey
WHERE fn.ActivoFlag = 1
  AND df.FechaCompleta = (
      SELECT MAX(FechaCompleta) FROM DimFecha
      WHERE Dia = 1 AND FechaCompleta <= CURDATE()
  )
GROUP BY dd.NombreDepartamento
ORDER BY CostoPerCapita DESC;

/* Dashboard resumen ejecutivo: KPIs globales del Data Warehouse */
SELECT
    (SELECT COUNT(DISTINCT EmpleadoKey)
     FROM FactNomina fn
     JOIN DimFecha df ON fn.FechaKey = df.FechaKey
     WHERE fn.ActivoFlag = 1
       AND df.FechaCompleta = (SELECT MAX(FechaCompleta) FROM DimFecha WHERE Dia = 1 AND FechaCompleta <= CURDATE())
    ) AS HeadcountActual,

    (SELECT ROUND(AVG(SalarioMensual), 2)
     FROM FactNomina fn
     JOIN DimFecha df ON fn.FechaKey = df.FechaKey
     WHERE fn.ActivoFlag = 1
       AND df.FechaCompleta = (SELECT MAX(FechaCompleta) FROM DimFecha WHERE Dia = 1 AND FechaCompleta <= CURDATE())
    ) AS SalarioPromedioActual,

    (SELECT SUM(DiasAusencia) FROM FactAusencias)
        AS TotalDiasAusenciaHistorico,

    (SELECT ROUND(AVG(Calificacion), 2) FROM FactEvaluaciones)
        AS CalificacionPromedioGlobal,

    (SELECT SUM(CostoCapacitacion) FROM FactCapacitaciones)
        AS InversionCapacitacionTotal,

    (SELECT ROUND(
        SUM(CASE WHEN Estado = 'Completada' THEN 1 ELSE 0 END) / COUNT(*) * 100, 1)
     FROM FactCapacitaciones)
        AS PctCapacitacionesCompletadas,

    (SELECT COUNT(DISTINCT EmpleadoKey) FROM FactAusencias)
        AS EmpleadosConAusencias,

    (SELECT COUNT(DISTINCT OficinaKey) FROM DimOficina)
        AS TotalOficinas;
