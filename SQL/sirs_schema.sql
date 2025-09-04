-- *********************************************************************
-- Script de creación de la base de datos SIRS conforme a IEEE-830
-- Fecha de generación: 2025-09-04T16:27:40-05:00
-- Motor: MySQL/MariaDB Ver 15.1 Distrib 10.4.32-MariaDB
-- Codificación: utf8mb4_spanish_ci
-- Zona horaria: -05:00
-- *********************************************************************

-- Crear la base de datos si no existe
CREATE DATABASE IF NOT EXISTS SIRS
CHARACTER SET utf8mb4
COLLATE utf8mb4_spanish_ci;

-- Usar la base de datos SIRS
USE SIRS;

-- Establecer zona horaria para la sesión
SET time_zone = '-05:00';

-- Crear tabla de roles
CREATE TABLE IF NOT EXISTS roles (
    id_rol INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del rol',
    nombre_rol VARCHAR(50) NOT NULL UNIQUE COMMENT 'Nombre del rol: Sofisticado, Aficionado, Secundario',
    descripcion TEXT COMMENT 'Descripción del rol'
) ENGINE=InnoDB COMMENT='Tabla de roles de usuario';

-- Crear tabla de usuarios
CREATE TABLE IF NOT EXISTS usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del usuario',
    nombre VARCHAR(100) NOT NULL COMMENT 'Nombre del usuario',
    apellido VARCHAR(100) NOT NULL COMMENT 'Apellido del usuario',
    email VARCHAR(150) NOT NULL UNIQUE COMMENT 'Correo electrónico del usuario',
    password VARCHAR(255) NOT NULL COMMENT 'Contraseña encriptada del usuario',
    id_rol INT NOT NULL COMMENT 'Llave foránea que relaciona el rol del usuario',
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
) ENGINE=InnoDB COMMENT='Tabla de usuarios del sistema';
-- Relación muchos a uno: muchos usuarios pueden tener un mismo rol

-- Crear tabla de proyectos
CREATE TABLE IF NOT EXISTS proyectos (
    id_proyecto INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del proyecto',
    nombre_proyecto VARCHAR(150) NOT NULL COMMENT 'Nombre del proyecto',
    descripcion TEXT COMMENT 'Descripción general del proyecto',
    perspectiva TEXT COMMENT 'Perspectiva del proyecto',
    id_usuario INT NOT NULL COMMENT 'Usuario que registró el proyecto',
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
) ENGINE=InnoDB COMMENT='Tabla de proyectos registrados';
-- Relación muchos a uno: un usuario puede tener muchos proyectos

-- Crear tabla de requisitos
CREATE TABLE IF NOT EXISTS requisitos (
    id_requisito INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del requisito',
    tipo ENUM('Funcional', 'No Funcional') NOT NULL COMMENT 'Tipo de requisito',
    nombre VARCHAR(150) NOT NULL COMMENT 'Nombre del requisito',
    descripcion TEXT COMMENT 'Descripción del requisito',
    prioridad ENUM('Alta', 'Media', 'Baja') DEFAULT 'Media' COMMENT 'Prioridad del requisito',
    id_proyecto INT NOT NULL COMMENT 'Proyecto al cual pertenece el requisito',
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
) ENGINE=InnoDB COMMENT='Tabla de requisitos funcionales y no funcionales';
-- Relación muchos a uno: muchos requisitos pertenecen a un proyecto

-- Crear tabla de checklist
CREATE TABLE IF NOT EXISTS checklist (
    id_checklist INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del checklist',
    item TEXT NOT NULL COMMENT 'Ítem del checklist',
    estado BOOLEAN DEFAULT FALSE COMMENT 'Estado del ítem (completado o no)',
    id_proyecto INT NOT NULL COMMENT 'Proyecto relacionado al checklist',
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
) ENGINE=InnoDB COMMENT='Tabla de checklist por proyecto';
-- Relación muchos a uno: muchos ítems por proyecto

-- Crear tabla de sprints
CREATE TABLE IF NOT EXISTS sprints (
    id_sprint INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del sprint',
    nombre VARCHAR(100) NOT NULL COMMENT 'Nombre del sprint',
    fecha_inicio DATE NOT NULL COMMENT 'Fecha de inicio del sprint',
    fecha_fin DATE NOT NULL COMMENT 'Fecha de finalización del sprint',
    observaciones TEXT COMMENT 'Notas u observaciones del sprint',
    id_proyecto INT NOT NULL COMMENT 'Proyecto al cual pertenece el sprint',
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
) ENGINE=InnoDB COMMENT='Tabla de sprints por proyecto';
-- Relación muchos a uno: un proyecto puede tener múltiples sprints

-- Crear tabla de documentos
CREATE TABLE IF NOT EXISTS documentos (
    id_documento INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del documento',
    nombre VARCHAR(150) NOT NULL COMMENT 'Nombre del documento',
    tipo ENUM('PDF', 'Word', 'Imagen', 'Otro') NOT NULL COMMENT 'Tipo de archivo',
    url TEXT NOT NULL COMMENT 'Ruta o enlace del archivo',
    id_proyecto INT NOT NULL COMMENT 'Proyecto relacionado al documento',
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
) ENGINE=InnoDB COMMENT='Tabla de documentos por proyecto';
-- Relación muchos a uno: varios documentos por proyecto

-- Crear tabla de PQRS
CREATE TABLE IF NOT EXISTS pqrs (
    id_pqrs INT AUTO_INCREMENT PRIMARY KEY COMMENT 'Llave primaria del PQRS',
    tipo ENUM('Petición', 'Queja', 'Reclamo', 'Sugerencia') NOT NULL COMMENT 'Tipo de PQRS',
    mensaje TEXT NOT NULL COMMENT 'Contenido del PQRS',
    respuesta TEXT COMMENT 'Respuesta por parte del sistema o admins',
    id_usuario INT NOT NULL COMMENT 'Usuario que generó el PQRS',
    id_proyecto INT DEFAULT NULL COMMENT 'Proyecto relacionado si aplica',
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario),
    FOREIGN KEY (id_proyecto) REFERENCES proyectos(id_proyecto)
) ENGINE=InnoDB COMMENT='Tabla de PQRS del sistema';
-- Relación muchos a uno: un usuario puede generar múltiples PQRS
-- Relación opcional: un PQRS puede estar asociado a un proyecto

-- *********************************************************************
-- Insertar datos ficticios para pruebas
-- *********************************************************************

-- Insertar roles de ejemplo
INSERT INTO roles (nombre_rol, descripcion)
VALUES 
('Sofisticado', 'Administrador del sistema con acceso total'),
('Aficionado', 'Analista con permisos medios'),
('Secundario', 'Cliente o usuario externo')
ON DUPLICATE KEY UPDATE nombre_rol = nombre_rol;

-- Insertar usuarios de prueba
INSERT INTO usuarios (nombre, apellido, email, password, id_rol)
VALUES 
('Santiago', 'Cárdenas', 'santiago@example.com', 'hashed_password1', 1),
('Shiuu', 'Valenzuela', 'shiuu@example.com', 'hashed_password2', 2),
('María José', 'Romero', 'maria@example.com', 'hashed_password3', 3)
ON DUPLICATE KEY UPDATE email = email;

-- Insertar proyecto de ejemplo
INSERT INTO proyectos (nombre_proyecto, descripcion, perspectiva, id_usuario)
VALUES 
('Sistema SIRS', 'Sistema para gestionar requisitos IEEE 830', 'Aplicación web interactiva para empresas de software', 1);

-- Insertar requisitos
INSERT INTO requisitos (tipo, nombre, descripcion, prioridad, id_proyecto)
VALUES 
('Funcional', 'Registrar Usuarios', 'Permite crear usuarios en el sistema', 'Alta', 1),
('No Funcional', 'Seguridad de Información', 'Proteger datos sensibles del sistema', 'Alta', 1);

-- Insertar checklist
INSERT INTO checklist (item, estado, id_proyecto)
VALUES 
('Verificar autenticación segura', TRUE, 1),
('Documentar requisitos funcionales', FALSE, 1);

-- Insertar sprint
INSERT INTO sprints (nombre, fecha_inicio, fecha_fin, observaciones, id_proyecto)
VALUES 
('Sprint 1', '2025-09-01', '2025-09-10', 'Primera fase de análisis', 1);

-- Insertar documento
INSERT INTO documentos (nombre, tipo, url, id_proyecto)
VALUES 
('Documento Requisitos', 'PDF', 'http://example.com/requisitos.pdf', 1);

-- Insertar PQRS
INSERT INTO pqrs (tipo, mensaje, respuesta, id_usuario, id_proyecto)
VALUES 
('Sugerencia', 'Agregar exportación a Word', 'Será considerado en próximos sprints.', 3, 1);

-- *********************************************************************
-- RESUMEN DE RELACIONES ENTRE TABLAS
-- *********************************************************************
/*
Relaciones:
1. roles.id_rol         ← usuarios.id_rol               (1:N)
2. usuarios.id_usuario  ← proyectos.id_usuario          (1:N)
3. proyectos.id_proyecto← requisitos.id_proyecto        (1:N)
4. proyectos.id_proyecto← checklist.id_proyecto         (1:N)
5. proyectos.id_proyecto← sprints.id_proyecto           (1:N)
6. proyectos.id_proyecto← documentos.id_proyecto        (1:N)
7. usuarios.id_usuario  ← pqrs.id_usuario               (1:N)
8. proyectos.id_proyecto← pqrs.id_proyecto (opcional)   (0:1)
*/
