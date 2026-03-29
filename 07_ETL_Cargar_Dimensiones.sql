USE RRHH_DW;

DROP PROCEDURE IF EXISTS sp_Cargar_DimOficina;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimOficina ()
BEGIN
    DECLARE v_Nuevos  INT DEFAULT 0;
    DECLARE v_Actualizados INT DEFAULT 0;

    -- Actualizar registros existentes (SCD Tipo 1)
    UPDATE DimOficina dw
    JOIN RRHH_OLTP.Oficinas src
        ON dw.OficinaID_OLTP = src.OficinaID
    SET dw.CodigoOficina = src.CodigoOficina,
        dw.Ciudad        = src.Ciudad,
        dw.Pais          = src.Pais,
        dw.Region        = src.Region,
        dw.CodigoPostal  = src.CodigoPostal
    WHERE dw.CodigoOficina <> src.CodigoOficina
       OR dw.Ciudad        <> src.Ciudad
       OR dw.Pais          <> src.Pais
       OR dw.Region        <> src.Region
       OR IFNULL(dw.CodigoPostal,'') <> IFNULL(src.CodigoPostal,'');

    SET v_Actualizados = ROW_COUNT();

    -- Insertar oficinas nuevas
    INSERT INTO DimOficina
    (OficinaID_OLTP, CodigoOficina, Ciudad, Pais, Region, CodigoPostal)
    SELECT src.OficinaID, src.CodigoOficina, src.Ciudad, src.Pais, src.Region, src.CodigoPostal
    FROM RRHH_OLTP.Oficinas src
    LEFT JOIN DimOficina dw ON dw.OficinaID_OLTP = src.OficinaID
    WHERE dw.OficinaKey IS NULL;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimOficina' AS Dimension, v_Nuevos AS Insertados, v_Actualizados AS Actualizados,
           (SELECT COUNT(*) FROM DimOficina) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_DimDepartamento;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimDepartamento ()
BEGIN
    DECLARE v_Nuevos  INT DEFAULT 0;
    DECLARE v_Actualizados INT DEFAULT 0;

    UPDATE DimDepartamento dw
    JOIN RRHH_OLTP.Departamentos src
        ON dw.DepartamentoID_OLTP = src.DepartamentoID
    SET dw.NombreDepartamento = src.NombreDepartamento,
        dw.Descripcion        = src.Descripcion
    WHERE dw.NombreDepartamento <> src.NombreDepartamento
       OR IFNULL(dw.Descripcion,'') <> IFNULL(src.Descripcion,'');

    SET v_Actualizados = ROW_COUNT();

    INSERT INTO DimDepartamento
    (DepartamentoID_OLTP, NombreDepartamento, Descripcion)
    SELECT src.DepartamentoID, src.NombreDepartamento, src.Descripcion
    FROM RRHH_OLTP.Departamentos src
    LEFT JOIN DimDepartamento dw ON dw.DepartamentoID_OLTP = src.DepartamentoID
    WHERE dw.DepartamentoKey IS NULL;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimDepartamento' AS Dimension, v_Nuevos AS Insertados, v_Actualizados AS Actualizados,
           (SELECT COUNT(*) FROM DimDepartamento) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_DimPuesto;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimPuesto ()
BEGIN
    DECLARE v_Nuevos  INT DEFAULT 0;
    DECLARE v_Actualizados INT DEFAULT 0;

    UPDATE DimPuesto dw
    JOIN RRHH_OLTP.Puestos src
        ON dw.PuestoID_OLTP = src.PuestoID
    SET dw.NombrePuesto  = src.NombrePuesto,
        dw.NivelSalarial = src.NivelSalarial,
        dw.SalarioMinimo = src.SalarioMinimo,
        dw.SalarioMaximo = src.SalarioMaximo
    WHERE dw.NombrePuesto  <> src.NombrePuesto
       OR dw.NivelSalarial <> src.NivelSalarial
       OR dw.SalarioMinimo <> src.SalarioMinimo
       OR dw.SalarioMaximo <> src.SalarioMaximo;

    SET v_Actualizados = ROW_COUNT();

    INSERT INTO DimPuesto
    (PuestoID_OLTP, NombrePuesto, NivelSalarial, SalarioMinimo, SalarioMaximo)
    SELECT src.PuestoID, src.NombrePuesto, src.NivelSalarial, src.SalarioMinimo, src.SalarioMaximo
    FROM RRHH_OLTP.Puestos src
    LEFT JOIN DimPuesto dw ON dw.PuestoID_OLTP = src.PuestoID
    WHERE dw.PuestoKey IS NULL;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimPuesto' AS Dimension, v_Nuevos AS Insertados, v_Actualizados AS Actualizados,
           (SELECT COUNT(*) FROM DimPuesto) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_DimEmpleado;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimEmpleado ()
BEGIN
    DECLARE v_Nuevos  INT DEFAULT 0;
    DECLARE v_Actualizados INT DEFAULT 0;

    -- Actualizar empleados existentes (SCD Tipo 1)
    UPDATE DimEmpleado dw
    JOIN RRHH_OLTP.Empleados src
        ON dw.EmpleadoID_OLTP = src.EmpleadoID
    SET dw.Identificacion      = src.Identificacion,
        dw.NombreCompleto      = CONCAT(src.Nombre, ' ', src.Apellidos),
        dw.Genero              = src.Genero,
        dw.EstadoCivil         = src.EstadoCivil,
        dw.Edad                = TIMESTAMPDIFF(YEAR, src.FechaNacimiento, CURDATE()),
        dw.FechaContratacion   = src.FechaContratacion,
        dw.AntiguedadAnios     = TIMESTAMPDIFF(YEAR, src.FechaContratacion, CURDATE()),
        dw.Activo              = src.Activo,
        dw.DepartamentoID_OLTP = src.DepartamentoID,
        dw.PuestoID_OLTP       = src.PuestoID,
        dw.OficinaID_OLTP      = src.OficinaID,
        dw.JefeID_OLTP         = src.JefeID;

    SET v_Actualizados = ROW_COUNT();

    -- Insertar empleados nuevos
    INSERT INTO DimEmpleado
    (EmpleadoID_OLTP, Identificacion, NombreCompleto, Genero, EstadoCivil, Edad,
     FechaContratacion, AntiguedadAnios, Activo,
     DepartamentoID_OLTP, PuestoID_OLTP, OficinaID_OLTP, JefeID_OLTP)
    SELECT
        src.EmpleadoID,
        src.Identificacion,
        CONCAT(src.Nombre, ' ', src.Apellidos),
        src.Genero,
        src.EstadoCivil,
        TIMESTAMPDIFF(YEAR, src.FechaNacimiento, CURDATE()),
        src.FechaContratacion,
        TIMESTAMPDIFF(YEAR, src.FechaContratacion, CURDATE()),
        src.Activo,
        src.DepartamentoID,
        src.PuestoID,
        src.OficinaID,
        src.JefeID
    FROM RRHH_OLTP.Empleados src
    LEFT JOIN DimEmpleado dw ON dw.EmpleadoID_OLTP = src.EmpleadoID
    WHERE dw.EmpleadoKey IS NULL;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimEmpleado' AS Dimension, v_Nuevos AS Insertados, v_Actualizados AS Actualizados,
           (SELECT COUNT(*) FROM DimEmpleado) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_DimTipoAusencia;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimTipoAusencia ()
BEGIN
    DECLARE v_Nuevos INT DEFAULT 0;

    INSERT IGNORE INTO DimTipoAusencia (TipoAusencia)
    SELECT DISTINCT TipoAusencia
    FROM RRHH_OLTP.Ausencias;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimTipoAusencia' AS Dimension, v_Nuevos AS Insertados, 0 AS Actualizados,
           (SELECT COUNT(*) FROM DimTipoAusencia) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_DimCapacitacion;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_DimCapacitacion ()
BEGIN
    DECLARE v_Nuevos  INT DEFAULT 0;
    DECLARE v_Actualizados INT DEFAULT 0;

    UPDATE DimCapacitacion dw
    JOIN RRHH_OLTP.Capacitaciones src
        ON dw.CapacitacionID_OLTP = src.CapacitacionID
    SET dw.NombreCapacitacion = src.NombreCapacitacion,
        dw.Proveedor          = src.Proveedor,
        dw.Costo              = src.Costo,
        dw.DuracionDias       = src.DuracionDias
    WHERE dw.NombreCapacitacion <> src.NombreCapacitacion
       OR dw.Proveedor          <> src.Proveedor
       OR dw.Costo              <> src.Costo
       OR dw.DuracionDias       <> src.DuracionDias;

    SET v_Actualizados = ROW_COUNT();

    INSERT INTO DimCapacitacion
    (CapacitacionID_OLTP, NombreCapacitacion, Proveedor, Costo, DuracionDias)
    SELECT src.CapacitacionID, src.NombreCapacitacion, src.Proveedor, src.Costo, src.DuracionDias
    FROM RRHH_OLTP.Capacitaciones src
    LEFT JOIN DimCapacitacion dw ON dw.CapacitacionID_OLTP = src.CapacitacionID
    WHERE dw.CapacitacionKey IS NULL;

    SET v_Nuevos = ROW_COUNT();

    SELECT 'DimCapacitacion' AS Dimension, v_Nuevos AS Insertados, v_Actualizados AS Actualizados,
           (SELECT COUNT(*) FROM DimCapacitacion) AS TotalRegistros;
END$$

DELIMITER ;

DROP PROCEDURE IF EXISTS sp_Cargar_Todas_Dimensiones;

DELIMITER $$

CREATE PROCEDURE sp_Cargar_Todas_Dimensiones ()
BEGIN
    CALL sp_Poblar_DimFecha('2023-01-01', '2025-12-31');
    CALL sp_Cargar_DimOficina();
    CALL sp_Cargar_DimDepartamento();
    CALL sp_Cargar_DimPuesto();
    CALL sp_Cargar_DimEmpleado();
    CALL sp_Cargar_DimTipoAusencia();
    CALL sp_Cargar_DimCapacitacion();

    SELECT '✓ Todas las dimensiones cargadas correctamente.' AS Estado;
END$$

DELIMITER ;

/* ejecutar */
CALL sp_Cargar_Todas_Dimensiones();
