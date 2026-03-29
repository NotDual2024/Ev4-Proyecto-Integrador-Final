USE RRHH_DW;

/* Se eliminan las tablas de hechos existentes para recrearlas de forma limpia. */
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS FactAusencias;
DROP TABLE IF EXISTS FactEvaluaciones;
DROP TABLE IF EXISTS FactCapacitaciones;
DROP TABLE IF EXISTS FactNomina;

SET FOREIGN_KEY_CHECKS = 1;

/* Utilizamos Fact para defenir las tablas de hechos (fact table en ingles) por simplicidad, cada una de estas guardan datos numericos principalmente para transacciones. */
CREATE TABLE FactAusencias (
    FactAusenciaKey    BIGINT AUTO_INCREMENT PRIMARY KEY,
    FechaKey           INT NOT NULL,
    EmpleadoKey        INT NOT NULL,
    OficinaKey         INT NOT NULL,
    DepartamentoKey    INT NOT NULL,
    TipoAusenciaKey    INT NOT NULL,
    -- Métricas
    CantidadAusencias  INT NOT NULL DEFAULT 1,
    DiasAusencia       INT NOT NULL,
    JustificadaFlag    TINYINT(1) NOT NULL,
    FOREIGN KEY (FechaKey)          REFERENCES DimFecha(FechaKey),
    FOREIGN KEY (EmpleadoKey)       REFERENCES DimEmpleado(EmpleadoKey),
    FOREIGN KEY (OficinaKey)        REFERENCES DimOficina(OficinaKey),
    FOREIGN KEY (DepartamentoKey)   REFERENCES DimDepartamento(DepartamentoKey),
    FOREIGN KEY (TipoAusenciaKey)   REFERENCES DimTipoAusencia(TipoAusenciaKey)
) ENGINE=InnoDB;

CREATE TABLE FactEvaluaciones (
    FactEvaluacionKey      BIGINT AUTO_INCREMENT PRIMARY KEY,
    FechaKey               INT NOT NULL,
    EmpleadoKey            INT NOT NULL,
    EvaluadorEmpleadoKey   INT NOT NULL,
    OficinaKey             INT NOT NULL,
    DepartamentoKey        INT NOT NULL,
    PuestoKey              INT NOT NULL,
    -- Métricas
    Calificacion           DECIMAL(3,1) NOT NULL,
    CantidadEvaluaciones   INT NOT NULL DEFAULT 1,
    FOREIGN KEY (FechaKey)               REFERENCES DimFecha(FechaKey),
    FOREIGN KEY (EmpleadoKey)            REFERENCES DimEmpleado(EmpleadoKey),
    FOREIGN KEY (EvaluadorEmpleadoKey)   REFERENCES DimEmpleado(EmpleadoKey),
    FOREIGN KEY (OficinaKey)             REFERENCES DimOficina(OficinaKey),
    FOREIGN KEY (DepartamentoKey)        REFERENCES DimDepartamento(DepartamentoKey),
    FOREIGN KEY (PuestoKey)              REFERENCES DimPuesto(PuestoKey)
) ENGINE=InnoDB;

CREATE TABLE FactCapacitaciones (
    FactCapacitacionKey    BIGINT AUTO_INCREMENT PRIMARY KEY,
    FechaKey               INT NOT NULL,
    EmpleadoKey            INT NOT NULL,
    CapacitacionKey        INT NOT NULL,
    OficinaKey             INT NOT NULL,
    DepartamentoKey        INT NOT NULL,
    PuestoKey              INT NOT NULL,
    -- Métricas
    Estado                 VARCHAR(20) NOT NULL,
    CalificacionObtenida   DECIMAL(5,2) NULL,
    CantidadAsignaciones   INT NOT NULL DEFAULT 1,
    CostoCapacitacion      DECIMAL(12,2) NOT NULL,
    FOREIGN KEY (FechaKey)          REFERENCES DimFecha(FechaKey),
    FOREIGN KEY (EmpleadoKey)       REFERENCES DimEmpleado(EmpleadoKey),
    FOREIGN KEY (CapacitacionKey)   REFERENCES DimCapacitacion(CapacitacionKey),
    FOREIGN KEY (OficinaKey)        REFERENCES DimOficina(OficinaKey),
    FOREIGN KEY (DepartamentoKey)   REFERENCES DimDepartamento(DepartamentoKey),
    FOREIGN KEY (PuestoKey)         REFERENCES DimPuesto(PuestoKey)
) ENGINE=InnoDB;

CREATE TABLE FactNomina (
    FactNominaKey       BIGINT AUTO_INCREMENT PRIMARY KEY,
    FechaKey            INT NOT NULL,
    EmpleadoKey         INT NOT NULL,
    OficinaKey          INT NOT NULL,
    DepartamentoKey     INT NOT NULL,
    PuestoKey           INT NOT NULL,
    -- Métricas
    SalarioMensual      DECIMAL(12,2) NOT NULL,
    Headcount           INT NOT NULL DEFAULT 1,
    ActivoFlag          TINYINT(1) NOT NULL,
    FOREIGN KEY (FechaKey)          REFERENCES DimFecha(FechaKey),
    FOREIGN KEY (EmpleadoKey)       REFERENCES DimEmpleado(EmpleadoKey),
    FOREIGN KEY (OficinaKey)        REFERENCES DimOficina(OficinaKey),
    FOREIGN KEY (DepartamentoKey)   REFERENCES DimDepartamento(DepartamentoKey),
    FOREIGN KEY (PuestoKey)         REFERENCES DimPuesto(PuestoKey)
) ENGINE=InnoDB;

/* Indices */
CREATE INDEX IX_FactAusencias_FechaKey        ON FactAusencias(FechaKey);
CREATE INDEX IX_FactEvaluaciones_FechaKey      ON FactEvaluaciones(FechaKey);
CREATE INDEX IX_FactCapacitaciones_FechaKey    ON FactCapacitaciones(FechaKey);
CREATE INDEX IX_FactNomina_FechaKey            ON FactNomina(FechaKey);

CREATE INDEX IX_FactNomina_EmpleadoKey         ON FactNomina(EmpleadoKey);
CREATE INDEX IX_FactAusencias_EmpleadoKey      ON FactAusencias(EmpleadoKey);
CREATE INDEX IX_FactEvaluaciones_EmpleadoKey   ON FactEvaluaciones(EmpleadoKey);

/* Validacion */
SELECT 'FactAusencias'      AS Tabla, COUNT(*) AS Registros FROM FactAusencias
UNION ALL
SELECT 'FactEvaluaciones',   COUNT(*) FROM FactEvaluaciones
UNION ALL
SELECT 'FactCapacitaciones', COUNT(*) FROM FactCapacitaciones
UNION ALL
SELECT 'FactNomina',         COUNT(*) FROM FactNomina;
