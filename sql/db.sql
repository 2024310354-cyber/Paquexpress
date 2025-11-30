-- Borrar base de datos previa
DROP DATABASE IF EXISTS paquexpress_db;
CREATE DATABASE paquexpress_db;
USE paquexpress_db;

-- 1. TABLA DE USUARIOS
CREATE TABLE tb_users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100),
    rol VARCHAR(20) DEFAULT 'agente', -- 'admin' o 'agente'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. TABLA DE PAQUETES
CREATE TABLE tb_paquetes (
    paquete_id INT AUTO_INCREMENT PRIMARY KEY,
    tracking_number VARCHAR(50) NOT NULL, 
    destinatario VARCHAR(100) NOT NULL,   
    direccion_entrega VARCHAR(255) NOT NULL,
    user_id INT NOT NULL,                 -- Agente asignado
    
    -- Estados
    estado VARCHAR(20) DEFAULT 'pendiente', -- 'pendiente', 'entregado'
    visto BOOLEAN DEFAULT FALSE,            -- NUEVO: Si el agente ya abrió el detalle
    
    -- Cierre
    ruta_foto VARCHAR(255) NULL,
    latitud DECIMAL(10, 8) NULL,
    longitud DECIMAL(11, 8) NULL,
    fecha_entrega TIMESTAMP NULL,
    
    FOREIGN KEY (user_id) REFERENCES tb_users(user_id)
);

-- 3. DATOS DE PRUEBA

-- Usuarios
INSERT INTO tb_users (username, password_hash, full_name, rol) VALUES 
('brayan', '202cb962ac59075b964b07152d234b70', 'Brayan JS', 'agente'),
('juan', '202cb962ac59075b964b07152d234b70', 'Juan Repartidor', 'agente'),
('admin', '202cb962ac59075b964b07152d234b70', 'Jefe de Logística', 'admin');

-- Paquetes
INSERT INTO tb_paquetes (tracking_number, destinatario, direccion_entrega, user_id, estado, visto) VALUES 
('PK-5001', 'Maria Lopez', 'Av. De la Luz #405', 1, 'pendiente', FALSE),
('PK-5002', 'Empresa Tech', 'Bernardo Quintana #100', 1, 'pendiente', FALSE),
('PK-9000', 'Cliente Final', 'Calle 5 de Mayo', 1, 'entregado', TRUE);