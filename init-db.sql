-- Script para configurar permisos en MySQL
-- Ejecutado automáticamente al iniciar el contenedor

-- Permitir que el usuario biblioteca_user se conecte desde cualquier host
CREATE USER IF NOT EXISTS 'biblioteca_user'@'%' IDENTIFIED BY 'biblioteca_pass_123';
GRANT ALL PRIVILEGES ON biblioteca_db.* TO 'biblioteca_user'@'%';

-- También permitir desde localhost
CREATE USER IF NOT EXISTS 'biblioteca_user'@'localhost' IDENTIFIED BY 'biblioteca_pass_123';
GRANT ALL PRIVILEGES ON biblioteca_db.* TO 'biblioteca_user'@'localhost';

-- Aplicar cambios
FLUSH PRIVILEGES;
