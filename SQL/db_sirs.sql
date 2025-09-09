-- ================================================================================================== --
-- Proyecto: SIRS - Base de Datos en MariaDB 10.4.32 (XAMPP MySQL Ver 15.1 Distrib 10.4.32-MariaDB)   --
-- Autor: Generado para el Ingeniero Andrés Felipe                                                     --
-- Propósito: Crear esquema normalizado (3FN), poblar datos ficticios y documentar relaciones         --
-- Notas: Sin eliminaciones en cascada; codificación utf8mb4_spanish_ci; zona horaria -05:00          --
-- Cumple: Buenas prácticas de diseño SQL y rendimiento (índices, tipos, restricciones)               --
-- ================================================================================================== --

-- ----------------------------- CONFIGURACIÓN DE SESIÓN -------------------------------------------- --
SET NAMES utf8mb4;                                      -- Establece juego de caracteres de la sesión
SET time_zone = '-05:00';                               -- Fija zona horaria por defecto (-05:00)
SET @OLD_SQL_MODE=@@SQL_MODE;                           -- Guarda el modo SQL actual
SET SQL_MODE='STRICT_ALL_TABLES,NO_ZERO_DATE';          -- Habilita modos estrictos y valida fechas

-- ----------------------------- CREACIÓN DE BASE DE DATOS ------------------------------------------- --
CREATE DATABASE IF NOT EXISTS sirs_db                      -- Crea la BD si no existe
  DEFAULT CHARACTER SET utf8mb4                           -- Define juego de caracteres para Unicode
  DEFAULT COLLATE utf8mb4_spanish_ci;                     -- Define intercalación compatible con tildes y ñ
-- Comentario: La intercalación 'utf8mb4_spanish_ci' garantiza ordenamiento y comparación en español.

USE sirs_db;                                              -- Selecciona la base de datos de trabajo

-- ----------------------------- PARÁMETROS GLOBALES/INFORMACIÓN ------------------------------------ --
-- ENGINE recomendado: InnoDB por soporte de FK y transacciones.
-- Evitar ON DELETE CASCADE por política; usar RESTRICT/NO ACTION para preservar integridad histórica.

-- ----------------------------- TABLA: roles (catálogo) --------------------------------------------- --
CREATE TABLE IF NOT EXISTS roles (                         -- Crea tabla de roles si no existe
  id_role        SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK rol',         -- PK entero pequeño
  nombre         VARCHAR(40)  NOT NULL COMMENT 'Nombre del rol (Administrador, Analista, Cliente)', -- Nombre
  descripcion    VARCHAR(255) NOT NULL COMMENT 'Descripción del rol',                 -- Detalle del rol
  activo         TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1=activo,0=inactivo',       -- Estado lógico
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_role),                               -- Define clave primaria
  UNIQUE KEY uq_roles_nombre (nombre)                  -- Evita duplicidad de nombres
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes de tabla
  COMMENT='Catálogo de roles: Sofisticado, Aficionado, Secundario';                  -- Comentario tabla
-- Relación esperada: 1:N con usuarios vía tabla de asignación usuario_rol (N:M conceptual).

-- ----------------------------- TABLA: usuarios ----------------------------------------------------- --
CREATE TABLE IF NOT EXISTS usuarios (                       -- Crea tabla de usuarios
  id_usuario     INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK usuario',          -- PK autoincremental
  nombre         VARCHAR(60)  NOT NULL COMMENT 'Nombre(s) del usuario',              -- Nombre
  apellido       VARCHAR(60)  NOT NULL COMMENT 'Apellido(s) del usuario',            -- Apellido
  email          VARCHAR(120) NOT NULL COMMENT 'Correo electrónico único',           -- Email
  password_hash  CHAR(60)     NOT NULL COMMENT 'Hash de contraseña (BCrypt/Argon2)', -- Hash seguro
  activo         TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1=activo,0=inactivo',      -- Estado
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_usuario),                               -- Clave primaria
  UNIQUE KEY uq_usuarios_email (email)                    -- Índice único por email
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Usuarios del SIRS';                                                                  -- Nota
-- No se permite eliminación en cascada; baja lógica mediante campo activo.

-- ----------------------------- TABLA: usuario_rol (asignación N:M) -------------------------------- --
CREATE TABLE IF NOT EXISTS usuario_rol (                    -- Tabla puente para N:M
  id_usuario     INT UNSIGNED NOT NULL COMMENT 'FK a usuarios.id_usuario',           -- Referencia usuario
  id_role        SMALLINT UNSIGNED NOT NULL COMMENT 'FK a roles.id_role',            -- Referencia rol
  asignado_en    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha de asignación', -- Audit
  PRIMARY KEY (id_usuario, id_role),                      -- PK compuesta para unicidad de asignación
  CONSTRAINT fk_ur_usuario FOREIGN KEY (id_usuario)       -- FK a usuarios
    REFERENCES usuarios (id_usuario)                      -- Referencia a PK usuarios
    ON UPDATE RESTRICT                                    -- Relación: N:M (usuarios-roles). Acciones: RESTRICT
    ON DELETE RESTRICT,                                   -- No se permite cascada; elimina restringida
  CONSTRAINT fk_ur_role FOREIGN KEY (id_role)             -- FK a roles
    REFERENCES roles (id_role)                            -- Referencia a PK roles
    ON UPDATE RESTRICT                                    -- Relaciones: N:M
    ON DELETE RESTRICT                                    -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Asignación de roles por usuario (N:M)';                                   -- Comentario
-- Comentario de relación: usuarios (1) —< usuario_rol >— (1) roles (Muchos a muchos).

-- ----------------------------- TABLA: proyectos ---------------------------------------------------- --
CREATE TABLE IF NOT EXISTS proyectos (                      -- Crea tabla de proyectos
  id_proyecto    INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK proyecto',         -- PK
  nombre         VARCHAR(120) NOT NULL COMMENT 'Nombre del proyecto',                -- Nombre
  descripcion    TEXT         NOT NULL COMMENT 'Descripción y necesidades del proyecto', -- Detalle
  id_propietario INT UNSIGNED NOT NULL COMMENT 'FK a usuarios (cliente/solicitante)', -- Propietario
  estado         ENUM('propuesto','en_progreso','en_revision','cerrado') NOT NULL DEFAULT 'propuesto' COMMENT 'Estado del proyecto', -- Estado
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_proyecto),                                -- Clave primaria
  KEY ix_proyectos_estado (estado),                         -- Índice por estado para consultas
  KEY ix_proyectos_propietario (id_propietario),            -- Índice FK para rendimiento
  CONSTRAINT fk_proyecto_propietario FOREIGN KEY (id_propietario) -- FK a usuarios
    REFERENCES usuarios (id_usuario)                        -- Referencia PK usuarios
    ON UPDATE RESTRICT                                      -- Relación: 1:N (usuario propietario a proyectos)
    ON DELETE RESTRICT                                      -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Proyectos gestionados para elaborar la IEEE-830';                          -- Nota

-- ----------------------------- TABLA: sprints ------------------------------------------------------ --
CREATE TABLE IF NOT EXISTS sprints (                        -- Crea tabla sprints
  id_sprint      INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK sprint',           -- PK
  id_proyecto    INT UNSIGNED NOT NULL COMMENT 'FK a proyectos.id_proyecto',         -- FK proyecto
  nombre         VARCHAR(80)  NOT NULL COMMENT 'Nombre del sprint',                  -- Nombre
  fecha_inicio   DATE         NOT NULL COMMENT 'Fecha de inicio del sprint',         -- Inicio
  fecha_fin      DATE         NOT NULL COMMENT 'Fecha de fin del sprint',            -- Fin
  observaciones  VARCHAR(255) NOT NULL DEFAULT '' COMMENT 'Observaciones generales', -- Observaciones
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_sprint),                                   -- Clave primaria
  KEY ix_sprints_proyecto (id_proyecto),                     -- Índice FK
  CONSTRAINT fk_sprint_proyecto FOREIGN KEY (id_proyecto)    -- Define FK proyecto
    REFERENCES proyectos (id_proyecto)                       -- Referencia PK proyectos
    ON UPDATE RESTRICT                                       -- Relación: 1:N (proyecto a sprints)
    ON DELETE RESTRICT                                       -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Sprints para seguimiento del proceso (RF 17-20)';                          -- Nota

-- ----------------------------- TABLA: requisitos --------------------------------------------------- --
CREATE TABLE IF NOT EXISTS requisitos (                      -- Crea tabla requisitos
  id_requisito   INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK requisito',        -- PK
  id_proyecto    INT UNSIGNED NOT NULL COMMENT 'FK a proyectos.id_proyecto',         -- FK proyecto
  tipo           ENUM('RF','RNF') NOT NULL COMMENT 'Tipo de requisito (Funcional/No Funcional)', -- Tipo
  codigo         VARCHAR(12) NOT NULL COMMENT 'Código interno (p.ej., RF-01, RNF-02)', -- Código
  titulo         VARCHAR(160) NOT NULL COMMENT 'Título corto del requisito',          -- Título
  descripcion    TEXT         NOT NULL COMMENT 'Descripción detallada del requisito', -- Descripción
  prioridad      ENUM('alta','media','baja') NOT NULL DEFAULT 'alta' COMMENT 'Prioridad', -- Prioridad
  activo         TINYINT(1)   NOT NULL DEFAULT 1 COMMENT '1=vigente,0=archivado',    -- Estado lógico
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_requisito),                                -- Clave primaria
  UNIQUE KEY uq_req_proy_codigo (id_proyecto, codigo),       -- Evita códigos duplicados por proyecto
  KEY ix_requisitos_tipo (tipo),                              -- Índice por tipo
  KEY ix_requisitos_proyecto (id_proyecto),                  -- Índice FK
  CONSTRAINT fk_requisito_proyecto FOREIGN KEY (id_proyecto) -- FK a proyectos
    REFERENCES proyectos (id_proyecto)                       -- Referencia PK proyectos
    ON UPDATE RESTRICT                                       -- Relación: 1:N (proyecto a requisitos)
    ON DELETE RESTRICT                                       -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Requisitos funcionales y no funcionales (RF 21-24, RNF)';                  -- Nota

-- ----------------------------- TABLA: checklist (cabecera por proyecto) ---------------------------- --
CREATE TABLE IF NOT EXISTS checklist (                       -- Crea cabecera de checklist por proyecto
  id_checklist   INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK checklist',        -- PK
  id_proyecto    INT UNSIGNED NOT NULL COMMENT 'FK a proyectos.id_proyecto',         -- FK proyecto
  creado_por     INT UNSIGNED NOT NULL COMMENT 'FK a usuarios.id_usuario (analista)',-- Usuario creador
  estado         ENUM('abierto','en_progreso','completado') NOT NULL DEFAULT 'abierto' COMMENT 'Estado checklist', -- Estado
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_checklist),                                  -- PK
  UNIQUE KEY uq_checklist_proyecto (id_proyecto),              -- Un checklist activo por proyecto
  KEY ix_checklist_creado_por (creado_por),                    -- Índice FK usuario
  CONSTRAINT fk_chk_proyecto FOREIGN KEY (id_proyecto)         -- FK a proyectos
    REFERENCES proyectos (id_proyecto)                         -- Referencia PK proyectos
    ON UPDATE RESTRICT                                         -- Relación: 1:1 (proyecto a checklist)
    ON DELETE RESTRICT,                                        -- Sin cascada
  CONSTRAINT fk_chk_usuario FOREIGN KEY (creado_por)           -- FK a usuarios
    REFERENCES usuarios (id_usuario)                           -- Referencia PK usuarios
    ON UPDATE RESTRICT                                         -- Relación: N:1 (checklist a usuario creador)
    ON DELETE RESTRICT                                         -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Checklist de verificación por proyecto (RF 09-12)';                        -- Nota

-- ----------------------------- TABLA: checklist_items (detalle) ----------------------------------- --
CREATE TABLE IF NOT EXISTS checklist_items (                 -- Crea detalle de checklist
  id_item        INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK item checklist',   -- PK
  id_checklist   INT UNSIGNED NOT NULL COMMENT 'FK a checklist.id_checklist',        -- FK cabecera
  descripcion    VARCHAR(255) NOT NULL COMMENT 'Descripción del ítem',               -- Descripción
  cumplido       TINYINT(1)   NOT NULL DEFAULT 0 COMMENT '0=no,1=sí',                -- Estado
  actualizado_por INT UNSIGNED NULL COMMENT 'FK usuario que actualiza',              -- Usuario
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Marca de tiempo', -- Audit
  PRIMARY KEY (id_item),                                     -- PK
  KEY ix_items_chk (id_checklist),                           -- Índice FK
  KEY ix_items_actualizador (actualizado_por),               -- Índice FK usuario
  CONSTRAINT fk_item_chk FOREIGN KEY (id_checklist)          -- FK a checklist
    REFERENCES checklist (id_checklist)                      -- Referencia PK checklist
    ON UPDATE RESTRICT                                       -- Relación: 1:N (checklist a items)
    ON DELETE RESTRICT,                                      -- Sin cascada
  CONSTRAINT fk_item_usuario FOREIGN KEY (actualizado_por)   -- FK a usuarios
    REFERENCES usuarios (id_usuario)                         -- Referencia PK usuarios
    ON UPDATE RESTRICT                                       -- Relación: N:1 (item a usuario actualizador)
    ON DELETE RESTRICT                                       -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Ítems de verificación de la norma IEEE-830';                               -- Nota

-- ----------------------------- TABLA: documentos --------------------------------------------------- --
CREATE TABLE IF NOT EXISTS documentos (                      -- Crea tabla documentos
  id_documento   INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK documento',        -- PK
  id_proyecto    INT UNSIGNED NOT NULL COMMENT 'FK a proyectos.id_proyecto',         -- FK proyecto
  tipo           ENUM('modelo','imagen','pdf','word','otro') NOT NULL COMMENT 'Tipo de documento', -- Tipo
  nombre_archivo VARCHAR(200) NOT NULL COMMENT 'Nombre del archivo almacenado',      -- Nombre
  url            VARCHAR(255) NOT NULL COMMENT 'Ruta o URL del recurso',             -- Ruta/URL
  estado         ENUM('pendiente','aprobado','rechazado') NOT NULL DEFAULT 'pendiente' COMMENT 'Estado documental', -- Estado
  creado_por     INT UNSIGNED NOT NULL COMMENT 'FK a usuarios.id_usuario (cargador)',-- Usuario cargador
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_documento),                                -- PK
  KEY ix_docs_proyecto (id_proyecto),                        -- Índice FK
  KEY ix_docs_creado_por (creado_por),                       -- Índice FK
  CONSTRAINT fk_doc_proyecto FOREIGN KEY (id_proyecto)       -- FK a proyectos
    REFERENCES proyectos (id_proyecto)                       -- Referencia PK proyectos
    ON UPDATE RESTRICT                                       -- Relación: 1:N (proyecto a documentos)
    ON DELETE RESTRICT,                                      -- Sin cascada
  CONSTRAINT fk_doc_usuario FOREIGN KEY (creado_por)         -- FK a usuarios
    REFERENCES usuarios (id_usuario)                         -- Referencia PK usuarios
    ON UPDATE RESTRICT                                       -- Relación: N:1 (documento a usuario creador)
    ON DELETE RESTRICT                                       -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='Documentos asociados al proyecto (RF 25-28)';                               -- Nota

-- ----------------------------- TABLA: pqrs --------------------------------------------------------- --
CREATE TABLE IF NOT EXISTS pqrs (                            -- Crea tabla de PQRS
  id_pqrs        INT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT 'PK PQRS',             -- PK
  id_usuario     INT UNSIGNED NOT NULL COMMENT 'FK a usuarios.id_usuario (autor)',   -- Usuario autor
  asunto         VARCHAR(160) NOT NULL COMMENT 'Asunto del mensaje',                 -- Asunto
  mensaje        TEXT         NOT NULL COMMENT 'Contenido de la petición/queja/etc.',-- Mensaje
  estado         ENUM('abierto','en_proceso','resuelto','cerrado') NOT NULL DEFAULT 'abierto' COMMENT 'Estado de atención', -- Estado
  creado_en      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Fecha creación', -- Audit
  actualizado_en TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT 'Fecha actualización', -- Audit
  PRIMARY KEY (id_pqrs),                                     -- PK
  KEY ix_pqrs_usuario (id_usuario),                          -- Índice FK
  CONSTRAINT fk_pqrs_usuario FOREIGN KEY (id_usuario)        -- FK a usuarios
    REFERENCES usuarios (id_usuario)                         -- Referencia PK usuarios
    ON UPDATE RESTRICT                                       -- Relación: 1:N (usuario a PQRS)
    ON DELETE RESTRICT                                       -- Sin cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci                   -- Ajustes
  COMMENT='PQRS del aplicativo (RF 29-32)';                                            -- Nota

-- ----------------------------- VISTAS ÚTILES (LECTURA) -------------------------------------------- --
CREATE OR REPLACE VIEW vw_proyectos_resumen AS               -- Crea vista de resumen de proyectos
SELECT                                                       -- Comienza la proyección
  p.id_proyecto,                                             -- Incluye id del proyecto
  p.nombre AS proyecto,                                      -- Alias de nombre de proyecto
  CONCAT(u.nombre,' ',u.apellido) AS propietario,            -- Concatena nombre completo del propietario
  p.estado,                                                  -- Estado del proyecto
  (SELECT COUNT(*) FROM requisitos r WHERE r.id_proyecto=p.id_proyecto) AS total_requisitos, -- Conteo req
  (SELECT COUNT(*) FROM documentos d WHERE d.id_proyecto=p.id_proyecto) AS total_documentos  -- Conteo docs
FROM proyectos p                                            -- Tabla base proyectos
JOIN usuarios u ON u.id_usuario=p.id_propietario;           -- Une con usuarios para propietario
-- Comentario: Optimiza consultas frecuentes de seguimiento (evita múltiples JOIN en frontend).

-- ----------------------------- ÍNDICES ADICIONALES (RENDIMIENTO) ---------------------------------- --
-- Nota: MariaDB crea índices para FKs automáticamente en InnoDB, pero se agregan explícitos por claridad.

-- ----------------------------- DATOS FICTICIOS (SEED) --------------------------------------------- --
INSERT INTO roles (nombre, descripcion) VALUES                -- Inserta roles de ejemplo
  ('Sofisticado','Administrador del sistema'),                -- Rol administrador
  ('Aficionado','Analista del sistema'),                      -- Rol analista
  ('Secundario','Cliente/Usuario externo');                   -- Rol cliente

INSERT INTO usuarios (nombre, apellido, email, password_hash) VALUES  -- Inserta usuarios demo
  ('Ana','Suárez','ana.suarez@example.com','$2y$10$hashhashhashhashhashhashhashhashhashhashhashh'), -- Usuario 1
  ('Bruno','Méndez','bruno.mendez@example.com','$2y$10$hashhashhashhashhashhashhashhashhashhashhashh'), -- Usuario 2
  ('Camila','Peña','camila.pena@example.com','$2y$10$hashhashhashhashhashhashhashhashhashhashhashh');   -- Usuario 3

INSERT INTO usuario_rol (id_usuario, id_role) VALUES          -- Asigna roles
  (1,1),                                                      -- Ana -> Sofisticado
  (2,2),                                                      -- Bruno -> Aficionado
  (3,3);                                                      -- Camila -> Secundario

INSERT INTO proyectos (nombre, descripcion, id_propietario, estado) VALUES -- Inserta proyectos
  ('SIRS Biblioteca Escolar','Aplicativo para gestionar SRS IEEE-830',3,'en_progreso'), -- Proyecto 1
  ('Gestión de Requisitos Comercial','Sistema para análisis y trazabilidad de RF/RNF',1,'propuesto'); -- Proyecto 2

INSERT INTO sprints (id_proyecto, nombre, fecha_inicio, fecha_fin, observaciones) VALUES -- Inserta sprints
  (1,'Sprint 1', '2025-08-01','2025-08-15','Levantamiento de información'),              -- Sprint 1
  (1,'Sprint 2', '2025-08-16','2025-08-31','Modelado y checklist'),                      -- Sprint 2
  (2,'Sprint 1', '2025-09-01','2025-09-14','Kickoff y alcance');                         -- Sprint 3

INSERT INTO requisitos (id_proyecto, tipo, codigo, titulo, descripcion, prioridad) VALUES -- Inserta requisitos
  (1,'RF','RF-01','Registrar Usuarios','El sistema debe permitir registrar usuarios.', 'alta'), -- RF
  (1,'RNF','RNF-01','Disponibilidad','El sistema debe operar 24/7.', 'alta'),                  -- RNF
  (2,'RF','RF-05','Registrar Proyectos','Registrar proyectos con su información básica.', 'alta'); -- RF

INSERT INTO checklist (id_proyecto, creado_por, estado) VALUES   -- Inserta checklist por proyecto
  (1,2,'en_progreso');                                           -- Checklist 1

INSERT INTO checklist_items (id_checklist, descripcion, cumplido, actualizado_por) VALUES -- Ítems
  (1,'Definir alcance y actores',1,2),                           -- Ítem 1
  (1,'Listar RF y RNF',0,2);                                     -- Ítem 2

INSERT INTO documentos (id_proyecto, tipo, nombre_archivo, url, estado, creado_por) VALUES -- Documentos
  (1,'pdf','ERS_SIRS.pdf','/docs/ERS_SIRS.pdf','aprobado',2),     -- Documento 1
  (1,'imagen','diagrama_ER.png','/img/er.png','pendiente',2);     -- Documento 2

INSERT INTO pqrs (id_usuario, asunto, mensaje, estado) VALUES     -- Inserta PQRS
  (3,'Duda sobre checklist','No encuentro el ítem de seguridad.','abierto'), -- PQRS 1
  (3,'Sugerencia','Agregar exportación a PDF del SRS.','en_proceso');        -- PQRS 2

-- ----------------------------- CONSULTAS DE VERIFICACIÓN RÁPIDA ----------------------------------- --
-- SELECT * FROM vw_proyectos_resumen;                          -- Ver resumen de proyectos
-- SELECT * FROM requisitos WHERE tipo='RF';                    -- Ver RF
-- SELECT * FROM checklist_items WHERE cumplido=0;              -- Ver pendientes del checklist

-- ----------------------------- BLOQUE DE RELACIONES (RESUMEN) ------------------------------------- --
/*
Tipo de relaciones y campos involucrados:

1) usuarios (1) ---< usuario_rol >--- (1) roles          [N:M] 
   - usuario_rol.id_usuario  -> usuarios.id_usuario
   - usuario_rol.id_role     -> roles.id_role

2) usuarios (1) ---< proyectos                             [1:N]
   - proyectos.id_propietario -> usuarios.id_usuario

3) proyectos (1) ---< sprints                               [1:N]
   - sprints.id_proyecto -> proyectos.id_proyecto

4) proyectos (1) ---< requisitos                             [1:N]
   - requisitos.id_proyecto -> proyectos.id_proyecto

5) proyectos (1) --- (1) checklist                           [1:1]
   - checklist.id_proyecto -> proyectos.id_proyecto (UNIQUE)

6) checklist (1) ---< checklist_items                        [1:N]
   - checklist_items.id_checklist -> checklist.id_checklist
   - checklist_items.actualizado_por -> usuarios.id_usuario (N:1)

7) proyectos (1) ---< documentos                             [1:N]
   - documentos.id_proyecto -> proyectos.id_proyecto
   - documentos.creado_por  -> usuarios.id_usuario (N:1)

8) usuarios (1) ---< pqrs                                    [1:N]
   - pqrs.id_usuario -> usuarios.id_usuario

Restricciones:
- Todas las FK usan ON UPDATE RESTRICT y ON DELETE RESTRICT (sin cascada).
- Integridad referencial orientada a preservación histórica y auditoría.
*/
-- ================================================================================================== --

-- ----------------------------- RESTAURA MODO SQL ORIGINAL ---------------------------------------- --
SET SQL_MODE=@OLD_SQL_MODE;                            -- Restaura el modo SQL anterior
-- Fin del script