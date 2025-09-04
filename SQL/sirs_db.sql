-- =============================================
-- Sistema de Información Requerimientos Software (SIRS)
-- Base de Datos para XAMPP MySQL (Ver 15.1 Distrib 10.4.32-MariaDB)
-- Autor: Sistema de Desarrollo SIRS
-- Fecha: 2024
-- Descripción: Base de datos para gestión de requerimientos IEEE-830
-- =============================================

-- Configuración inicial de zona horaria
SET time_zone = '-05:00'; -- Establecer zona horaria Colombia (UTC-5)

-- Crear base de datos si no existe
CREATE DATABASE IF NOT EXISTS sirs_db -- Base de datos principal del sistema
CHARACTER SET utf8mb4 -- Conjunto de caracteres para soportar español
COLLATE utf8mb4_spanish_ci; -- Collation específica para español

-- Seleccionar la base de datos
USE sirs_db; -- Usar la base de datos SIRS

-- =============================================
-- TABLA: roles
-- Descripción: Almacena los tipos de roles del sistema
-- =============================================
CREATE TABLE IF NOT EXISTS roles ( -- Crear tabla de roles si no existe
    id_rol INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del rol
    nombre_rol VARCHAR(50) NOT NULL, -- Nombre descriptivo del rol
    descripcion TEXT, -- Descripción detallada del rol
    nivel_acceso TINYINT UNSIGNED NOT NULL DEFAULT 1, -- Nivel de acceso (1-3)
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación del registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_rol), -- Llave primaria
    UNIQUE KEY uk_nombre_rol (nombre_rol), -- Índice único para nombre de rol
    INDEX idx_nivel_acceso (nivel_acceso) -- Índice para optimizar búsquedas por nivel
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Tabla de roles del sistema';

-- =============================================
-- TABLA: usuarios
-- Descripción: Almacena información de usuarios del sistema
-- =============================================
CREATE TABLE IF NOT EXISTS usuarios ( -- Crear tabla de usuarios si no existe
    id_usuario INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del usuario
    nombre VARCHAR(100) NOT NULL, -- Nombre del usuario
    apellido VARCHAR(100) NOT NULL, -- Apellido del usuario
    email VARCHAR(150) NOT NULL, -- Correo electrónico único
    password_hash VARCHAR(255) NOT NULL, -- Contraseña encriptada
    id_rol INT UNSIGNED NOT NULL, -- Rol asignado al usuario (FK)
    categoria_profesional VARCHAR(100), -- Categoría profesional del usuario
    responsabilidad TEXT, -- Descripción de responsabilidades
    activo BOOLEAN DEFAULT TRUE, -- Estado del usuario
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de registro
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de última actualización
    PRIMARY KEY (id_usuario), -- Llave primaria
    UNIQUE KEY uk_email (email), -- Índice único para email
    INDEX idx_rol (id_rol), -- Índice para optimizar búsquedas por rol
    INDEX idx_activo (activo), -- Índice para filtrar usuarios activos
    CONSTRAINT fk_usuarios_roles -- Relación: usuarios N:1 roles
        FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Tabla de usuarios del sistema';

-- =============================================
-- TABLA: proyectos
-- Descripción: Almacena información de proyectos
-- =============================================
CREATE TABLE IF NOT EXISTS proyectos ( -- Crear tabla de proyectos si no existe
    id_proyecto INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del proyecto
    nombre_proyecto VARCHAR(200) NOT NULL, -- Nombre del proyecto
    descripcion TEXT, -- Descripción del proyecto
    alcance TEXT, -- Alcance del proyecto según IEEE-830
    proposito TEXT, -- Propósito del proyecto
    equipo_desarrollo TEXT, -- Información del equipo de desarrollo
    id_usuario_creador INT UNSIGNED NOT NULL, -- Usuario que creó el proyecto (FK)
    id_usuario_analista INT UNSIGNED, -- Analista asignado al proyecto (FK)
    estado ENUM('activo', 'en_proceso', 'completado', 'cancelado') DEFAULT 'activo', -- Estado del proyecto
    fecha_inicio DATE, -- Fecha de inicio del proyecto
    fecha_fin DATE, -- Fecha estimada de finalización
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_proyecto), -- Llave primaria
    INDEX idx_usuario_creador (id_usuario_creador), -- Índice para creador
    INDEX idx_usuario_analista (id_usuario_analista), -- Índice para analista
    INDEX idx_estado (estado), -- Índice para estado
    INDEX idx_fechas (fecha_inicio, fecha_fin), -- Índice compuesto para fechas
    CONSTRAINT fk_proyectos_usuario_creador -- Relación: proyectos N:1 usuarios (creador)
        FOREIGN KEY (id_usuario_creador) REFERENCES usuarios(id_usuario)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE, -- Actualizar en cascada
    CONSTRAINT fk_proyectos_usuario_analista -- Relación: proyectos N:1 usuarios (analista)
        FOREIGN KEY (id_usuario_analista) REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL -- Permitir NULL si se elimina el analista
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Tabla de proyectos';

-- =============================================
-- TABLA: checklist_items
-- Descripción: Catálogo de ítems del checklist IEEE-830
-- =============================================
CREATE TABLE IF NOT EXISTS checklist_items ( -- Crear tabla de ítems de checklist si no existe
    id_item INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del ítem
    codigo_item VARCHAR(20) NOT NULL, -- Código del ítem (ej: 1.1, 1.2.3)
    nombre_item VARCHAR(200) NOT NULL, -- Nombre del ítem
    descripcion TEXT, -- Descripción del ítem
    categoria VARCHAR(100), -- Categoría del ítem
    obligatorio BOOLEAN DEFAULT TRUE, -- Si el ítem es obligatorio
    orden INT UNSIGNED, -- Orden de visualización
    activo BOOLEAN DEFAULT TRUE, -- Estado del ítem
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    PRIMARY KEY (id_item), -- Llave primaria
    UNIQUE KEY uk_codigo_item (codigo_item), -- Índice único para código
    INDEX idx_categoria (categoria), -- Índice para categoría
    INDEX idx_orden (orden) -- Índice para ordenamiento
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Catálogo de ítems del checklist';

-- =============================================
-- TABLA: proyecto_checklist
-- Descripción: Checklist específico de cada proyecto
-- =============================================
CREATE TABLE IF NOT EXISTS proyecto_checklist ( -- Crear tabla de checklist por proyecto si no existe
    id_checklist INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único
    id_proyecto INT UNSIGNED NOT NULL, -- Proyecto asociado (FK)
    id_item INT UNSIGNED NOT NULL, -- Ítem del checklist (FK)
    cumplido BOOLEAN DEFAULT FALSE, -- Estado de cumplimiento
    observaciones TEXT, -- Observaciones del analista
    fecha_verificacion DATETIME, -- Fecha de verificación
    id_usuario_verificador INT UNSIGNED, -- Usuario que verificó (FK)
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_checklist), -- Llave primaria
    UNIQUE KEY uk_proyecto_item (id_proyecto, id_item), -- Índice único compuesto
    INDEX idx_proyecto (id_proyecto), -- Índice para proyecto
    INDEX idx_cumplido (cumplido), -- Índice para estado de cumplimiento
    CONSTRAINT fk_checklist_proyecto -- Relación: proyecto_checklist N:1 proyectos
        FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE, -- Actualizar en cascada
    CONSTRAINT fk_checklist_item -- Relación: proyecto_checklist N:1 checklist_items
        FOREIGN KEY (id_item) REFERENCES checklist_items(id_item)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE, -- Actualizar en cascada
    CONSTRAINT fk_checklist_usuario -- Relación: proyecto_checklist N:1 usuarios
        FOREIGN KEY (id_usuario_verificador) REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL -- Permitir NULL si se elimina el usuario
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Checklist de proyectos';

-- =============================================
-- TABLA: sprints
-- Descripción: Sprints de desarrollo de proyectos
-- =============================================
CREATE TABLE IF NOT EXISTS sprints ( -- Crear tabla de sprints si no existe
    id_sprint INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del sprint
    id_proyecto INT UNSIGNED NOT NULL, -- Proyecto asociado (FK)
    nombre_sprint VARCHAR(100) NOT NULL, -- Nombre del sprint
    objetivo TEXT, -- Objetivo del sprint
    fecha_inicio DATE NOT NULL, -- Fecha de inicio
    fecha_fin DATE NOT NULL, -- Fecha de finalización
    estado ENUM('planificado', 'en_progreso', 'completado', 'cancelado') DEFAULT 'planificado', -- Estado del sprint
    observaciones TEXT, -- Observaciones del sprint
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_sprint), -- Llave primaria
    INDEX idx_proyecto (id_proyecto), -- Índice para proyecto
    INDEX idx_fechas (fecha_inicio, fecha_fin), -- Índice compuesto para fechas
    INDEX idx_estado (estado), -- Índice para estado
    CONSTRAINT fk_sprints_proyecto -- Relación: sprints N:1 proyectos
        FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Sprints de proyectos';

-- =============================================
-- TABLA: requisitos
-- Descripción: Requisitos funcionales y no funcionales
-- =============================================
CREATE TABLE IF NOT EXISTS requisitos ( -- Crear tabla de requisitos si no existe
    id_requisito INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del requisito
    id_proyecto INT UNSIGNED NOT NULL, -- Proyecto asociado (FK)
    codigo_requisito VARCHAR(20) NOT NULL, -- Código del requisito (RF01, RNF01)
    nombre_requisito VARCHAR(200) NOT NULL, -- Nombre del requisito
    tipo ENUM('funcional', 'no_funcional') NOT NULL, -- Tipo de requisito
    caracteristicas TEXT, -- Características del requisito
    descripcion TEXT NOT NULL, -- Descripción detallada
    prioridad ENUM('alta', 'media', 'baja') DEFAULT 'media', -- Prioridad del requisito
    estado ENUM('propuesto', 'aprobado', 'implementado', 'rechazado') DEFAULT 'propuesto', -- Estado
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_requisito), -- Llave primaria
    UNIQUE KEY uk_proyecto_codigo (id_proyecto, codigo_requisito), -- Índice único compuesto
    INDEX idx_proyecto (id_proyecto), -- Índice para proyecto
    INDEX idx_tipo (tipo), -- Índice para tipo
    INDEX idx_prioridad (prioridad), -- Índice para prioridad
    INDEX idx_estado (estado), -- Índice para estado
    CONSTRAINT fk_requisitos_proyecto -- Relación: requisitos N:1 proyectos
        FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Requisitos de proyectos';

-- =============================================
-- TABLA: documentos
-- Descripción: Documentos asociados a proyectos
-- =============================================
CREATE TABLE IF NOT EXISTS documentos ( -- Crear tabla de documentos si no existe
    id_documento INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del documento
    id_proyecto INT UNSIGNED NOT NULL, -- Proyecto asociado (FK)
    nombre_documento VARCHAR(200) NOT NULL, -- Nombre del documento
    tipo_documento ENUM('modelo', 'imagen', 'pdf', 'word', 'otro') NOT NULL, -- Tipo de documento
    ruta_archivo VARCHAR(500), -- Ruta del archivo en el servidor
    tamaño_archivo BIGINT UNSIGNED, -- Tamaño en bytes
    descripcion TEXT, -- Descripción del documento
    version VARCHAR(20), -- Versión del documento
    id_usuario_subida INT UNSIGNED NOT NULL, -- Usuario que subió el documento (FK)
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_documento), -- Llave primaria
    INDEX idx_proyecto (id_proyecto), -- Índice para proyecto
    INDEX idx_tipo (tipo_documento), -- Índice para tipo
    INDEX idx_usuario (id_usuario_subida), -- Índice para usuario
    CONSTRAINT fk_documentos_proyecto -- Relación: documentos N:1 proyectos
        FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE, -- Actualizar en cascada
    CONSTRAINT fk_documentos_usuario -- Relación: documentos N:1 usuarios
        FOREIGN KEY (id_usuario_subida) REFERENCES usuarios(id_usuario)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='Documentos de proyectos';

-- =============================================
-- TABLA: pqrs
-- Descripción: Peticiones, Quejas, Reclamos y Sugerencias
-- =============================================
CREATE TABLE IF NOT EXISTS pqrs ( -- Crear tabla de PQRS si no existe
    id_pqrs INT UNSIGNED NOT NULL AUTO_INCREMENT, -- Identificador único del PQRS
    id_usuario INT UNSIGNED NOT NULL, -- Usuario que creó el PQRS (FK)
    tipo_pqrs ENUM('peticion', 'queja', 'reclamo', 'sugerencia') NOT NULL, -- Tipo de PQRS
    asunto VARCHAR(200) NOT NULL, -- Asunto del PQRS
    descripcion TEXT NOT NULL, -- Descripción detallada
    estado ENUM('abierto', 'en_proceso', 'cerrado') DEFAULT 'abierto', -- Estado del PQRS
    respuesta TEXT, -- Respuesta al PQRS
    id_usuario_responde INT UNSIGNED, -- Usuario que responde (FK)
    fecha_respuesta DATETIME, -- Fecha de respuesta
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Fecha de creación
    fecha_actualizacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP, -- Fecha de actualización
    PRIMARY KEY (id_pqrs), -- Llave primaria
    INDEX idx_usuario (id_usuario), -- Índice para usuario creador
    INDEX idx_tipo (tipo_pqrs), -- Índice para tipo
    INDEX idx_estado (estado), -- Índice para estado
    INDEX idx_fecha (fecha_creacion), -- Índice para fecha
    CONSTRAINT fk_pqrs_usuario -- Relación: pqrs N:1 usuarios (creador)
        FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
        ON DELETE RESTRICT -- No permitir eliminación en cascada
        ON UPDATE CASCADE, -- Actualizar en cascada
    CONSTRAINT fk_pqrs_usuario_responde -- Relación: pqrs N:1 usuarios (quien responde)
        FOREIGN KEY (id_usuario_responde) REFERENCES usuarios(id_usuario)
        ON DELETE SET NULL -- Permitir NULL si se elimina el usuario
        ON UPDATE CASCADE -- Actualizar en cascada
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_spanish_ci COMMENT='PQRS del sistema';

-- =============================================
-- INSERCIÓN DE DATOS DE PRUEBA
-- =============================================

-- Insertar roles del sistema
INSERT INTO roles (nombre_rol, descripcion, nivel_acceso) VALUES -- Insertar roles predefinidos
('Sofisticado', 'Administrador con acceso total al sistema', 3), -- Rol administrador
('Aficionado', 'Analista con permisos de gestión de proyectos', 2), -- Rol analista
('Secundario', 'Cliente con acceso limitado', 1); -- Rol cliente

-- Insertar usuarios de prueba
INSERT INTO usuarios (nombre, apellido, email, password_hash, id_rol, categoria_profesional, responsabilidad) VALUES -- Insertar usuarios ficticios
('Juan', 'Martínez', 'admin@sirs.com', '$2y$10$YourHashedPasswordHere1', 1, 'TSU en Informática', 'Control y manejo del sistema en general'), -- Administrador
('María', 'González', 'analista1@sirs.com', '$2y$10$YourHashedPasswordHere2', 2, 'Técnico en Programación de Software', 'Análisis de información, diseño y programación'), -- Analista 1
('Carlos', 'Rodríguez', 'analista2@sirs.com', '$2y$10$YourHashedPasswordHere3', 2, 'Técnico en Programación de Software', 'Análisis de información, diseño y programación'), -- Analista 2
('Ana', 'López', 'cliente1@empresa.com', '$2y$10$YourHashedPasswordHere4', 3, NULL, NULL), -- Cliente 1
('Pedro', 'Sánchez', 'cliente2@empresa.com', '$2y$10$YourHashedPasswordHere5', 3, NULL, NULL); -- Cliente 2

-- Insertar proyectos de prueba
INSERT INTO proyectos (nombre_proyecto, descripcion, alcance, proposito, equipo_desarrollo, id_usuario_creador, id_usuario_analista, estado, fecha_inicio) VALUES -- Insertar proyectos ficticios
('Sistema de Gestión Académica', 'Aplicativo web para gestión de estudiantes y notas', 'Sistema completo de gestión académica incluyendo matrícula, calificaciones y reportes', 'Optimizar los procesos académicos de la institución', 'Equipo Alpha: 3 desarrolladores, 1 diseñador', 4, 2, 'en_proceso', '2024-01-15'), -- Proyecto 1
('E-commerce Móvil', 'Aplicación móvil para ventas en línea', 'Desarrollo de aplicación Android/iOS con carrito de compras y pagos en línea', 'Incrementar las ventas mediante canal móvil', 'Equipo Beta: 2 desarrolladores, 1 tester', 5, 3, 'activo', '2024-02-01'); -- Proyecto 2

-- Insertar ítems del checklist IEEE-830
INSERT INTO checklist_items (codigo_item, nombre_item, descripcion, categoria, obligatorio, orden) VALUES -- Insertar ítems estándar IEEE-830
('1.1', 'Propósito', 'Define el propósito del documento de requisitos', 'Introducción', TRUE, 1), -- Ítem 1.1
('1.2', 'Alcance', 'Define el alcance del sistema software', 'Introducción', TRUE, 2), -- Ítem 1.2
('1.3', 'Personal involucrado', 'Lista del personal involucrado en el proyecto', 'Introducción', TRUE, 3), -- Ítem 1.3
('1.4', 'Definiciones y abreviaturas', 'Glosario de términos utilizados', 'Introducción', TRUE, 4), -- Ítem 1.4
('2.1', 'Perspectiva del producto', 'Contexto del sistema dentro del entorno', 'Descripción general', TRUE, 5), -- Ítem 2.1
('2.2', 'Características de usuarios', 'Perfiles de usuarios del sistema', 'Descripción general', TRUE, 6), -- Ítem 2.2
('3.1', 'Requisitos funcionales', 'Lista de requisitos funcionales', 'Requisitos específicos', TRUE, 7), -- Ítem 3.1
('3.2', 'Requisitos no funcionales', 'Lista de requisitos no funcionales', 'Requisitos específicos', TRUE, 8); -- Ítem 3.2

-- Insertar checklist para proyectos
INSERT INTO proyecto_checklist (id_proyecto, id_item, cumplido, observaciones, fecha_verificacion, id_usuario_verificador) VALUES -- Asignar checklist a proyectos
(1, 1, TRUE, 'Propósito claramente definido', '2024-01-20 10:30:00', 2), -- Proyecto 1, ítem 1.1
(1, 2, TRUE, 'Alcance bien delimitado', '2024-01-20 11:00:00', 2), -- Proyecto 1, ítem 1.2
(1, 3, TRUE, 'Personal identificado correctamente', '2024-01-21 09:00:00', 2), -- Proyecto 1, ítem 1.3
(1, 4, FALSE, 'Falta completar algunas definiciones', NULL, NULL), -- Proyecto 1, ítem 1.4
(2, 1, TRUE, 'Propósito definido', '2024-02-05 14:00:00', 3), -- Proyecto 2, ítem 1.1
(2, 2, FALSE, 'Pendiente definir alcance completo', NULL, NULL); -- Proyecto 2, ítem 1.2

-- Insertar sprints
INSERT INTO sprints (id_proyecto, nombre_sprint, objetivo, fecha_inicio, fecha_fin, estado, observaciones) VALUES -- Crear sprints de ejemplo
(1, 'Sprint 1 - Análisis', 'Completar análisis de requisitos y diseño inicial', '2024-01-15', '2024-01-29', 'completado', 'Sprint completado exitosamente'), -- Sprint 1 del proyecto 1
(1, 'Sprint 2 - Desarrollo Base', 'Desarrollar módulos de autenticación y usuarios', '2024-01-30', '2024-02-13', 'en_progreso', 'En desarrollo'), -- Sprint 2 del proyecto 1
(2, 'Sprint 1 - Prototipo', 'Crear prototipo funcional de la aplicación', '2024-02-01', '2024-02-15', 'en_progreso', 'Desarrollo del prototipo'); -- Sprint 1 del proyecto 2

-- Insertar requisitos funcionales
INSERT INTO requisitos (id_proyecto, codigo_requisito, nombre_requisito, tipo, caracteristicas, descripcion, prioridad, estado) VALUES -- Insertar requisitos de ejemplo
(1, 'RF01', 'Registro de Estudiantes', 'funcional', 'Los estudiantes deben poder registrarse en el sistema', 'El sistema debe permitir el registro de nuevos estudiantes con datos básicos: nombre, apellido, identificación, email', 'alta', 'aprobado'), -- RF01 proyecto 1
(1, 'RF02', 'Gestión de Calificaciones', 'funcional', 'Los profesores pueden ingresar y modificar notas', 'Sistema de ingreso de calificaciones con validaciones y cálculo automático de promedios', 'alta', 'aprobado'), -- RF02 proyecto 1
(1, 'RNF01', 'Tiempo de Respuesta', 'no_funcional', 'El sistema debe ser rápido', 'Tiempo de respuesta menor a 3 segundos para operaciones normales', 'alta', 'aprobado'), -- RNF01 proyecto 1
(2, 'RF01', 'Carrito de Compras', 'funcional', 'Funcionalidad de carrito de compras', 'Los usuarios pueden agregar, modificar y eliminar productos del carrito', 'alta', 'propuesto'), -- RF01 proyecto 2
(2, 'RNF01', 'Compatibilidad Móvil', 'no_funcional', 'Compatible con Android e iOS', 'La aplicación debe funcionar en Android 8+ e iOS 12+', 'alta', 'aprobado'); -- RNF01 proyecto 2

-- Insertar documentos
INSERT INTO documentos (id_proyecto, nombre_documento, tipo_documento, ruta_archivo, tamaño_archivo, descripcion, version, id_usuario_subida) VALUES -- Insertar documentos ficticios
(1, 'Diagrama de Casos de Uso', 'imagen', '/uploads/proyecto1/casos_uso.png', 524288, 'Diagrama UML de casos de uso del sistema', '1.0', 2), -- Documento 1
(1, 'Manual de Usuario Preliminar', 'pdf', '/uploads/proyecto1/manual_v1.pdf', 2097152, 'Versión preliminar del manual de usuario', '0.1', 2), -- Documento 2
(2, 'Mockups de Interfaz', 'imagen', '/uploads/proyecto2/mockups.jpg', 1048576, 'Diseños preliminares de la interfaz móvil', '1.0', 3); -- Documento 3

-- Insertar PQRS
INSERT INTO pqrs (id_usuario, tipo_pqrs, asunto, descripcion, estado) VALUES -- Insertar PQRS de ejemplo
(4, 'sugerencia', 'Agregar módulo de reportes', 'Sería útil tener un módulo que genere reportes automáticos en PDF', 'abierto'), -- PQRS 1
(5, 'peticion', 'Acceso a documentación técnica', 'Solicito acceso a la documentación técnica del API', 'en_proceso'), -- PQRS 2
(4, 'queja', 'Lentitud en el sistema', 'El sistema está muy lento en las horas pico', 'cerrado'); -- PQRS 3

-- Actualizar PQRS cerrado con respuesta
UPDATE pqrs SET -- Actualizar PQRS con respuesta
    respuesta = 'Hemos optimizado el rendimiento del sistema. Por favor verifique nuevamente.', -- Texto de respuesta
    id_usuario_responde = 1, -- Usuario que responde
    fecha_respuesta = '2024-02-10 15:30:00', -- Fecha de respuesta
    estado = 'cerrado' -- Estado cerrado
WHERE id_pqrs = 3; -- Para el PQRS 3

-- =============================================
-- VISTAS ÚTILES PARA EL SISTEMA
-- =============================================

-- Vista de proyectos con información completa
CREATE OR REPLACE VIEW v_proyectos_completos AS -- Vista para consultar proyectos con detalles
SELECT 
    p.id_proyecto, -- ID del proyecto
    p.nombre_proyecto, -- Nombre del proyecto
    p.estado, -- Estado actual
    CONCAT(uc.nombre, ' ', uc.apellido) AS creador, -- Nombre completo del creador
    CONCAT(ua.nombre, ' ', ua.apellido) AS analista, -- Nombre completo del analista
    COUNT(DISTINCT r.id_requisito) AS total_requisitos, -- Total de requisitos
    COUNT(DISTINCT s.id_sprint) AS total_sprints -- Total de sprints
FROM proyectos p
LEFT JOIN usuarios uc ON p.id_usuario_creador = uc.id_usuario -- Join con creador
LEFT JOIN usuarios ua ON p.id_usuario_analista = ua.id_usuario -- Join con analista
LEFT JOIN requisitos r ON p.id_proyecto = r.id_proyecto -- Join con requisitos
LEFT JOIN sprints s ON p.id_proyecto = s.id_proyecto -- Join con sprints
GROUP BY p.id_proyecto; -- Agrupar por proyecto

-- =============================================
-- PROCEDIMIENTOS ALMACENADOS
-- =============================================

-- Procedimiento para asignar analista a proyecto
DELIMITER $$ -- Cambiar delimitador
CREATE PROCEDURE sp_asignar_analista( -- Crear procedimiento
    IN p_id_proyecto INT UNSIGNED, -- Parámetro: ID del proyecto
    IN p_id_analista INT UNSIGNED -- Parámetro: ID del analista
)
BEGIN
    -- Verificar que el usuario sea analista (rol Aficionado)
    IF EXISTS (SELECT 1 FROM usuarios u JOIN roles r ON u.id_rol = r.id_rol 
               WHERE u.id_usuario = p_id_analista AND r.nombre_rol = 'Aficionado') THEN -- Validar rol
        UPDATE proyectos -- Actualizar proyecto
        SET id_usuario_analista = p_id_analista -- Asignar analista
        WHERE id_proyecto = p_id_proyecto; -- Para el proyecto especificado
        
        SELECT 'Analista asignado correctamente' AS mensaje; -- Mensaje de éxito
    ELSE
        SELECT 'El usuario no tiene rol de analista' AS mensaje; -- Mensaje de error
    END IF;
END$$
DELIMITER ; -- Restaurar delimitador

-- =============================================
-- TRIGGERS
-- =============================================

-- Trigger para validar fechas de sprint
DELIMITER $$ -- Cambiar delimitador
CREATE TRIGGER trg_validar_fechas_sprint -- Crear trigger
BEFORE INSERT ON sprints -- Antes de insertar en sprints
FOR EACH ROW -- Para cada fila
BEGIN
    IF NEW.fecha_fin <= NEW.fecha_inicio THEN -- Validar fechas
        SIGNAL SQLSTATE '45000' -- Lanzar error
        SET MESSAGE_TEXT = 'La fecha de fin debe ser posterior a la fecha de inicio'; -- Mensaje de error
    END IF;
END$$
DELIMITER ; -- Restaurar delimitador

-- =============================================
-- ÍNDICES ADICIONALES PARA OPTIMIZACIÓN
-- =============================================

-- Índices para mejorar búsquedas frecuentes
CREATE INDEX idx_proyectos_estado_fecha ON proyectos(estado, fecha_creacion); -- Índice compuesto para búsquedas comunes
CREATE INDEX idx_requisitos_proyecto_tipo ON requisitos(id_proyecto, tipo); -- Índice para filtrar requisitos por proyecto y tipo
CREATE INDEX idx_pqrs_usuario_estado ON pqrs(id_usuario, estado); -- Índice para PQRS de usuario por estado

/* =============================================
   DOCUMENTACIÓN DE RELACIONES DE LA BASE DE DATOS
   =============================================
   
   RELACIONES ENTRE TABLAS:
   
   1. usuarios -> roles (N:1)
      Campo relacionado: usuarios.id_rol -> roles.id_rol
      Descripción: Cada usuario tiene un único rol asignado
   
   2. proyectos -> usuarios [creador] (N:1)
      Campo relacionado: proyectos.id_usuario_creador -> usuarios.id_usuario
      Descripción: Cada proyecto es creado por un usuario
   
   3. proyectos -> usuarios [analista] (N:1)
      Campo relacionado: proyectos.id_usuario_analista -> usuarios.id_usuario
      Descripción: Cada proyecto puede tener un analista asignado
   
   4. proyecto_checklist -> proyectos (N:1)
      Campo relacionado: proyecto_checklist.id_proyecto -> proyectos.id_proyecto
      Descripción: Cada ítem del checklist pertenece a un proyecto
   
   5. proyecto_checklist -> checklist_items (N:1)
      Campo relacionado: proyecto_checklist.id_item -> checklist_items.id_item
      Descripción: Cada registro referencia un ítem del catálogo
   
   6. proyecto_checklist -> usuarios (N:1)
      Campo relacionado: proyecto_checklist.id_usuario_verificador -> usuarios.id_usuario
      Descripción: Usuario que verificó el ítem del checklist
   
   7. sprints -> proyectos (N:1)
      Campo relacionado: sprints.id_proyecto -> proyectos.id_proyecto
      Descripción: Cada sprint pertenece a un proyecto
   
   8. requisitos -> proyectos (N:1)
      Campo relacionado: requisitos.id_proyecto -> proyectos.id_proyecto
      Descripción: Cada requisito pertenece a un proyecto
   
   9. documentos -> proyectos (N:1)
      Campo relacionado: documentos.id_proyecto -> proyectos.id_proyecto
      Descripción: Cada documento pertenece a un proyecto
   
   10. documentos -> usuarios (N:1)
       Campo relacionado: documentos.id_usuario_subida -> usuarios.id_usuario
       Descripción: Usuario que subió el documento
   
   11. pqrs -> usuarios [creador] (N:1)
       Campo relacionado: pqrs.id_usuario -> usuarios.id_usuario
       Descripción: Usuario que creó el PQRS
   
   12. pqrs -> usuarios [responde] (N:1)
       Campo relacionado: pqrs.id_usuario_responde -> usuarios.id_usuario
       Descripción: Usuario que responde el PQRS
   
   =============================================*/
