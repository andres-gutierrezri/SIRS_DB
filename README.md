# SIRS_DB — Base de Datos MariaDB (XAMPP 10.4.32)

Este proyecto contiene el **script SQL** y el **MER** (Mermaid) para el *Sistema de Información de Requerimientos Software (SIRS)* conforme a la norma **IEEE 830**. La base de datos está en **utf8mb4_spanish_ci** y asume zona horaria **-05:00**.

## Requisitos
- XAMPP con MariaDB **10.4.32** o compatible.
- Privilegios para crear base de datos y tablas.
- (Opcional) `mariadb`/`mysql` cliente CLI.

## Instalación rápida
```bash
# 1) Abrir consola de MariaDB
mysql -u root -p

# 2) Ejecutar el script
SOURCE SQL/sirs_schema.sql;
```

> El script crea la BD `sirs_db` y todas las tablas con índices y datos de ejemplo. No utiliza `ON DELETE CASCADE` (se define `RESTRICT/NO ACTION`).

## Zona horaria y colación
- Se ajusta la sesión con `SET SESSION time_zone='-05:00';`.
- La BD y tablas se crean en `utf8mb4` con colación `utf8mb4_spanish_ci` para admitir **tildes y ñ**.

## Archivos
- `SQL/sirs_schema.sql` — Script DDL/DML comentado **línea por línea**.
- `ER/mermaid_erd.mmd` — MER en Mermaid (puede previsualizarse en VSCode con extensiones Mermaid).
- `.gitignore` — Reglas básicas para un repositorio de datos.
- Este `README.md`.

## Verificación rápida
```sql
-- Consultar conteo de tablas
SELECT COUNT(*) AS tablas FROM information_schema.tables WHERE table_schema='sirs_db';

-- Consultar datos de referencia
SELECT * FROM sirs_db.roles;
SELECT * FROM sirs_db.usuarios;
SELECT * FROM sirs_db.proyectos;
```

## Subir a GitHub
1. Cree un repo nuevo (público o privado) en GitHub.
2. En la carpeta raíz de este proyecto, ejecute:
   ```bash
   git init
   git add .
   git commit -m "SIRS_DB: esquema MariaDB 10.4.32 con 3FN"
   git branch -M main
   git remote add origin <URL_DE_SU_REPO>
   git push -u origin main
   ```

## Subir a GitLab
1. Cree un proyecto nuevo en GitLab.
2. Vincule el remoto y empuje:
   ```bash
   git init
   git add .
   git commit -m "SIRS_DB: esquema MariaDB 10.4.32 con 3FN"
   git branch -M main
   git remote add origin <URL_DE_SU_PROYECTO>
   git push -u origin main
   ```

## Notas
- Las contraseñas se almacenan como **hash** (campo `password_hash`), deje que la aplicación aplique `bcrypt/argon2id`.
- Los *demo hashes* incluidos son **placeholders**.
- Para ambientes productivos configure `sql_mode` y `time_zone` en `my.cnf`.