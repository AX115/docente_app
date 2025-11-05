USE tareas_db;

CREATE DATABASE IF NOT EXISTS tareas_db;
USE tareas_db;

-- Tabla de grupos (actualizada)
CREATE TABLE IF NOT EXISTS grupos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nombre_grupo VARCHAR(50) NOT NULL,
    alumnos_inscritos INT DEFAULT 0,
    grado VARCHAR(20),
    turno VARCHAR(20),
    docente_titular VARCHAR(100),
    salon VARCHAR(20),
    activo BOOLEAN DEFAULT TRUE,
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de tareas (actualizada con todas las columnas)
CREATE TABLE IF NOT EXISTS tareas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(200) NOT NULL,
    descripcion VARCHAR(500),
    fecha_limite DATETIME NULL,
    grupo_id INT NOT NULL,
    acepta_entrega BOOLEAN DEFAULT TRUE,
    estado VARCHAR(50) DEFAULT 'Pendiente',
    fecha_creacion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (grupo_id) REFERENCES grupos(id)
);

-- Tabla de alumnos
CREATE TABLE IF NOT EXISTS alumnos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    grupo_id INT NOT NULL,
    nombre_completo VARCHAR(100) NOT NULL,
    matricula VARCHAR(20) UNIQUE,
    activo BOOLEAN DEFAULT TRUE,
    fecha_inscripcion TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (grupo_id) REFERENCES grupos(id) ON DELETE CASCADE,
    INDEX idx_grupo_id (grupo_id),
    INDEX idx_matricula (matricula)
);

-- Tabla de asistencias
CREATE TABLE IF NOT EXISTS asistencias (
    id INT PRIMARY KEY AUTO_INCREMENT,
    grupo_id INT NOT NULL,
    alumno_id INT NOT NULL,
    fecha DATE NOT NULL,
    estado VARCHAR(20) NOT NULL DEFAULT 'presente',
    observaciones VARCHAR(200),
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (grupo_id) REFERENCES grupos(id) ON DELETE CASCADE,
    FOREIGN KEY (alumno_id) REFERENCES alumnos(id) ON DELETE CASCADE,
    UNIQUE KEY unique_asistencia (alumno_id, fecha),
    INDEX idx_grupo_fecha (grupo_id, fecha),
    INDEX idx_alumno_fecha (alumno_id, fecha)
);

ALTER TABLE tareas ADD COLUMN calificacion DECIMAL(5,2) NULL;
select * from grupos;
select * from tareas;
select * from alumnos;

-- Insertar datos de ejemplo en grupos
INSERT INTO grupos (nombre_grupo, alumnos_inscritos, grado, turno, docente_titular, salon) VALUES
('Grupo 1A', 25, '5to Primaria', 'Matutino', 'Prof. Ana García', 'Salón 101'),
('Grupo 2B', 30, '6to Primaria', 'Matutino', 'Prof. Carlos López', 'Salón 102'),
('Grupo 3C', 28, '4to Primaria', 'Vespertino', 'Prof. María Rodríguez', 'Salón 201'),
('Grupo 4D', 22, '5to Primaria', 'Vespertino', 'Prof. Pedro Martínez', 'Salón 202');

-- Insertar datos de ejemplo en tareas
INSERT INTO tareas (titulo, descripcion, fecha_limite, grupo_id, acepta_entrega, estado) VALUES
('Tarea de Matemáticas', 'Resolver los ejercicios de la página 45', '2025-11-15 23:59:00', 1, TRUE, 'Pendiente'),
('Proyecto de Ciencias', 'Investigación sobre el sistema solar', '2025-11-20 23:59:00', 1, TRUE, 'Pendiente'),
('Lectura de Español', 'Leer el capítulo 3 y hacer resumen', '2025-11-10 23:59:00', 2, TRUE, 'Pendiente'),
('Ejercicios de Historia', 'Contestar el cuestionario de la revolución', '2025-11-12 23:59:00', 2, FALSE, 'Entregada'),
('Dibujo Artístico', 'Crear un paisaje con acuarelas', '2025-11-25 23:59:00', 3, TRUE, 'Pendiente'),
('Práctica de Música', 'Aprender la canción "Do Re Mi"', '2025-11-18 23:59:00', 4, TRUE, 'Pendiente');

-- Insertar alumnos de prueba para Grupo A
INSERT INTO alumnos (grupo_id, nombre_completo, matricula) VALUES
(1, 'Juan Pérez García', 'MAT2024001'),
(1, 'María López Hernández', 'MAT2024002'),
(1, 'Carlos Rodríguez Martínez', 'MAT2024003');

-- Insertar alumnos de prueba para Grupo B
INSERT INTO alumnos (grupo_id, nombre_completo, matricula) VALUES
(2, 'Ana García López', 'MAT2024004'),
(2, 'Pedro Martínez Sánchez', 'MAT2024005'),
(2, 'Laura Fernández Díaz', 'MAT2024006');
