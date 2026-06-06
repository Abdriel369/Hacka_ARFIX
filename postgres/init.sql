-- ARVoice Maintenance System - Inicialización de Base de Datos
-- Este script se ejecuta automáticamente cuando el contenedor PostgreSQL arranca por primera vez

-- ── Tabla de sesiones de mantenimiento ──────────────────────────────────────
CREATE TABLE IF NOT EXISTS maintenance_sessions (
    id BIGSERIAL PRIMARY KEY,
    machine_id VARCHAR(20) NOT NULL,
    machine_name VARCHAR(200) NOT NULL,
    technician_id VARCHAR(50) NOT NULL,
    technician_name VARCHAR(100),
    procedure_name VARCHAR(100) NOT NULL,
    total_steps INT NOT NULL DEFAULT 0,
    completed_steps INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'IN_PROGRESS',
    observations TEXT,
    started_at TIMESTAMP DEFAULT NOW(),
    completed_at TIMESTAMP,

    CONSTRAINT valid_status CHECK (status IN ('IN_PROGRESS', 'COMPLETED', 'PAUSED', 'CANCELLED'))
);

-- ── Tabla de inventario de maquinaria ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS machines (
    id VARCHAR(20) PRIMARY KEY,
    nombre VARCHAR(200) NOT NULL,
    tipo VARCHAR(100) NOT NULL,
    ubicacion VARCHAR(200),
    numero_serie VARCHAR(100),
    ciclo_mantenimiento_horas INT DEFAULT 1000,
    ultimo_mantenimiento TIMESTAMP,
    proximo_mantenimiento TIMESTAMP,
    activa BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW()
);

-- ── Tabla de técnicos ────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS technicians (
    id VARCHAR(50) PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    apellido VARCHAR(100) NOT NULL,
    email VARCHAR(200),
    nivel VARCHAR(20) DEFAULT 'BASICO',
    activo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT NOW(),

    CONSTRAINT valid_nivel CHECK (nivel IN ('BASICO', 'INTERMEDIO', 'AVANZADO', 'EXPERTO'))
);

-- ── Datos iniciales de prueba ─────────────────────────────────────────────────
INSERT INTO machines (id, nombre, tipo, ubicacion, ciclo_mantenimiento_horas)
VALUES
    ('M001', 'Compresor Atlas Copco GA55', 'Compresor de tornillo', 'Planta A - Área 1', 2000),
    ('M002', 'Banda Transportadora BT-400', 'Transporte industrial', 'Planta A - Línea 2', 500),
    ('M003', 'Torno CNC Haas ST-10', 'Maquinado CNC', 'Planta B - Taller CNC', 1000),
    ('M004', 'PC Industrial Advantech', 'Control y monitoreo', 'Planta A - Control', 8760)
ON CONFLICT (id) DO NOTHING;

INSERT INTO technicians (id, nombre, apellido, nivel)
VALUES
    ('T001', 'Carlos', 'Ramírez', 'AVANZADO'),
    ('T002', 'María', 'González', 'INTERMEDIO'),
    ('T003', 'José', 'Hernández', 'BASICO')
ON CONFLICT (id) DO NOTHING;

-- ── Índices para consultas frecuentes ────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_sessions_machine ON maintenance_sessions(machine_id);
CREATE INDEX IF NOT EXISTS idx_sessions_technician ON maintenance_sessions(technician_id);
CREATE INDEX IF NOT EXISTS idx_sessions_status ON maintenance_sessions(status);
CREATE INDEX IF NOT EXISTS idx_sessions_started ON maintenance_sessions(started_at DESC);

-- ── Vista de resumen ─────────────────────────────────────────────────────────
CREATE OR REPLACE VIEW maintenance_summary AS
SELECT
    m.id AS machine_id,
    m.nombre AS machine_name,
    COUNT(s.id) AS total_sessions,
    COUNT(CASE WHEN s.status = 'COMPLETED' THEN 1 END) AS completed_sessions,
    MAX(s.completed_at) AS last_maintenance,
    AVG(EXTRACT(EPOCH FROM (s.completed_at - s.started_at))/60) AS avg_duration_minutes
FROM machines m
LEFT JOIN maintenance_sessions s ON m.id = s.machine_id
GROUP BY m.id, m.nombre;

-- Confirmación
DO $$ BEGIN
    RAISE NOTICE 'ARVoice DB inicializada correctamente. Tablas: maintenance_sessions, machines, technicians';
END $$;
