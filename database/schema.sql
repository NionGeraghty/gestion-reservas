SET NAMES utf8mb4;
DROP TABLE IF EXISTS reserva_evento;
DROP TABLE IF EXISTS reserva;

CREATE TABLE reserva (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nombre_huesped VARCHAR(100) NOT NULL,
    email_huesped VARCHAR(254) NOT NULL,
    nombre_alojamiento VARCHAR(150) NOT NULL,
    fecha_entrada DATE NOT NULL,
    fecha_salida DATE NOT NULL,
    estado ENUM('pendiente','confirmada','cancelada') NOT NULL DEFAULT 'pendiente',
    importe DECIMAL(10,2) NOT NULL,
    notas TEXT NULL,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_reserva_estado (estado),
    INDEX idx_reserva_fechas (fecha_entrada, fecha_salida),
    CONSTRAINT fecha_valida CHECK (fecha_salida>fecha_entrada),
    CONSTRAINT importe_valido CHECK (importe >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE reserva_evento (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reserva_id INT UNSIGNED NOT NULL,
    tipo ENUM ('creada','confirmada','cancelada') NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    fecha_creacion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_evento_reserva (reserva_id),
    CONSTRAINT fk_evento_reserva FOREIGN KEY (reserva_id) REFERENCES reserva(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Datos de ejemplo
-- Todas las fechas son relativas al día de la importación (CURDATE()),
-- así siempre hay estancias pasadas, actuales y futuras.

INSERT INTO reserva (id, nombre_huesped, email_huesped, nombre_alojamiento, fecha_entrada, fecha_salida, estado, importe, notas, fecha_creacion) VALUES
(1,  'María José Fernández López',     'mariajose.fernandez@example.com', 'Casa Rural El Robledal',       CURDATE() + INTERVAL 18 DAY,  CURDATE() + INTERVAL 20 DAY,  'pendiente',  180.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 4 DAY,  '18:42:00')),
(2,  'Íñigo Etxeberria Ruiz',          'inigo.etxeberria@example.com',    'Hotel Rural Valle del Jerte',  CURDATE() + INTERVAL 46 DAY,  CURDATE() + INTERVAL 50 DAY,  'cancelada',  520.00, 'Viajan con un perro pequeño',                TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '10:15:00')),
(3,  'Lucía Martín Sánchez',           'lucia.martin@example.com',        'Hotel Casa Palacio Los Arcos', CURDATE() - INTERVAL 37 DAY,  CURDATE() - INTERVAL 35 DAY,  'confirmada', 220.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 52 DAY, '12:05:00')),
(4,  'Javier Rodríguez Gil',           'javier.rodriguez@example.com',    'Apartamentos Plaza Mayor',     CURDATE() - INTERVAL 17 DAY,  CURDATE() - INTERVAL 14 DAY,  'confirmada', 225.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '09:20:00')),
(5,  'Carmen Ruiz Delgado',            'carmen.ruiz@example.com',         'Casa Rural El Robledal',       CURDATE() - INTERVAL 10 DAY,  CURDATE() - INTERVAL 8 DAY,   'cancelada',  180.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '20:30:00')),
(6,  'José Antonio Pérez Moreno',      'joseantonio.perez@example.com',   'Hotel Casa Palacio Los Arcos', CURDATE() - INTERVAL 2 DAY,   CURDATE() + INTERVAL 2 DAY,   'confirmada', 440.00, 'Llegada tardía, sobre las 23:00',            TIMESTAMP(CURDATE() - INTERVAL 18 DAY, '08:55:00')),
(7,  'Ana Belén Castro Núñez',         'anabelen.castro@example.com',     'Casa Rural La Fragua',         CURDATE() - INTERVAL 1 DAY,   CURDATE() + INTERVAL 1 DAY,   'confirmada', 190.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '19:10:00')),
(8,  'Sergio Navarro Blanco',          'sergio.navarro@example.com',      'Apartamentos Plaza Mayor',     CURDATE() + INTERVAL 9 DAY,   CURDATE() + INTERVAL 15 DAY,  'confirmada', 450.00, 'Necesitan cuna para un bebé',                TIMESTAMP(CURDATE() - INTERVAL 11 DAY, '14:25:00')),
(9,  'María Luisa Gómez Herrera',      'marialuisa.gomez@example.com',    'Hotel Rural Valle del Jerte',  CURDATE() + INTERVAL 11 DAY,  CURDATE() + INTERVAL 13 DAY,  'pendiente',  260.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 2 DAY,  '22:14:00')),
(10, 'Raúl Domínguez Vega',            'raul.dominguez@example.com',      'Hotel Spa Termas del Tajo',    CURDATE() + INTERVAL 32 DAY,  CURDATE() + INTERVAL 35 DAY,  'pendiente',  420.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 1 DAY,  '11:02:00')),
(11, 'Elena Torres Marín',             'elena.torres@example.com',        'Casa Rural La Fragua',         CURDATE() + INTERVAL 47 DAY,  CURDATE() + INTERVAL 50 DAY,  'confirmada', 285.00, 'Viajan con perro',                           TIMESTAMP(CURDATE() - INTERVAL 7 DAY,  '17:40:00')),
(12, 'Marta Jiménez Ortiz',            'marta.jimenez@example.com',       'Hotel Spa Termas del Tajo',    CURDATE() + INTERVAL 25 DAY,  CURDATE() + INTERVAL 27 DAY,  'cancelada',  280.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '13:30:00')),
(13, 'José Luis Sanz Romero',          'joseluis.sanz@example.com',       'Hotel Casa Palacio Los Arcos', CURDATE() + INTERVAL 65 DAY,  CURDATE() + INTERVAL 69 DAY,  'pendiente',  480.00, 'Solicitan habitación con vistas a la plaza', TIMESTAMP(CURDATE() - INTERVAL 5 DAY,  '10:45:00')),
(14, 'Laura Moreno Díaz',              'laura.moreno@example.com',        'Apartamentos Plaza Mayor',     CURDATE() + INTERVAL 88 DAY,  CURDATE() + INTERVAL 91 DAY,  'confirmada', 225.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 8 DAY,  '16:50:00')),
(15, 'Francisco Javier López Serrano', 'fjavier.lopez@example.com',       'Casa Rural El Robledal',       CURDATE() + INTERVAL 116 DAY, CURDATE() + INTERVAL 119 DAY, 'cancelada',  270.00, NULL,                                         TIMESTAMP(CURDATE() - INTERVAL 16 DAY, '12:00:00'));

INSERT INTO reserva_evento (reserva_id, tipo, descripcion, fecha_creacion) VALUES
(1,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 4 DAY,  '18:42:00')),
(2,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 29 DAY, '10:15:00')),
(2,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 28 DAY, '09:30:00')),
(2,  'cancelada',  'Reserva cancelada por el huésped',    TIMESTAMP(CURDATE() - INTERVAL 9 DAY,  '17:05:00')),
(3,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 52 DAY, '12:05:00')),
(3,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 52 DAY, '16:40:00')),
(4,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '09:20:00')),
(4,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 34 DAY, '13:10:00')),
(5,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 24 DAY, '20:30:00')),
(5,  'cancelada',  'Reserva cancelada por el huésped',    TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '11:45:00')),
(6,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 18 DAY, '08:55:00')),
(6,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 18 DAY, '10:20:00')),
(7,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 14 DAY, '19:10:00')),
(7,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 13 DAY, '09:00:00')),
(8,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 11 DAY, '14:25:00')),
(8,  'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 10 DAY, '10:05:00')),
(9,  'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 2 DAY,  '22:14:00')),
(10, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 1 DAY,  '11:02:00')),
(11, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 7 DAY,  '17:40:00')),
(11, 'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 6 DAY,  '09:15:00')),
(12, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 20 DAY, '13:30:00')),
(12, 'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 19 DAY, '10:00:00')),
(12, 'cancelada',  'Reserva cancelada por el huésped',    TIMESTAMP(CURDATE() - INTERVAL 3 DAY,  '19:20:00')),
(13, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 5 DAY,  '10:45:00')),
(14, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 8 DAY,  '16:50:00')),
(14, 'confirmada', 'Reserva confirmada',                  TIMESTAMP(CURDATE() - INTERVAL 8 DAY,  '18:30:00')),
(15, 'creada',     'Reserva creada',                      TIMESTAMP(CURDATE() - INTERVAL 16 DAY, '12:00:00')),
(15, 'cancelada',  'Reserva cancelada por falta de pago', TIMESTAMP(CURDATE() - INTERVAL 12 DAY, '09:40:00'));