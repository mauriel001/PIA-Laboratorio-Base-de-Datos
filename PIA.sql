

-- Creación de la base de datos
CREATE DATABASE IF NOT EXISTS BuenasNoches;
USE BuenasNoches;

-- Tabla de Hoteles
CREATE TABLE IF NOT EXISTS Hoteles (
    idHotel INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(100) NOT NULL,
    direccion VARCHAR(200) NOT NULL,
    telefono VARCHAR(20) NOT NULL
);

-- Tabla de Habitaciones
CREATE TABLE IF NOT EXISTS Habitaciones (
    idHabitacion INT AUTO_INCREMENT PRIMARY KEY,
    idHotel INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    capacidadMax INT NOT NULL,
    precioNoche DECIMAL(10,2) NOT NULL,
    estado ENUM('Ocupada','Desocupada') DEFAULT 'Desocupada',
    FOREIGN KEY (idHotel) REFERENCES Hoteles(idHotel)
);

-- Tabla de Clientes/Huéspedes
CREATE TABLE IF NOT EXISTS Clientes (
    idCliente INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    apellidoPaterno VARCHAR(50) NOT NULL,
    apellidoMaterno VARCHAR(50),
    telefono VARCHAR(20),
    correo VARCHAR(100) UNIQUE,
    identificacion VARCHAR(50) UNIQUE,
    RFC VARCHAR(20) UNIQUE,
    cuentaObligatoria VARCHAR(30) NOT NULL,
    cuentaOpcional VARCHAR(30)
);

-- Tabla de Reservaciones
CREATE TABLE IF NOT EXISTS Reservaciones (
    idReservacion INT AUTO_INCREMENT PRIMARY KEY,
    idCliente INT NOT NULL,
    idHabitacion INT NOT NULL,
    fechaInicio DATE NOT NULL,
    fechaFin DATE NOT NULL,
    checkIn DATETIME,
    checkOut DATETIME,
    totalEstadia DECIMAL(10,2),
    otrosCargos DECIMAL(10,2),
    FOREIGN KEY (idCliente) REFERENCES Clientes(idCliente),
    FOREIGN KEY (idHabitacion) REFERENCES Habitaciones(idHabitacion)
);

-- Tabla de Empleados
CREATE TABLE IF NOT EXISTS Empleados (
    idEmpleado INT AUTO_INCREMENT PRIMARY KEY,
    idHotel INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellidoPaterno VARCHAR(50) NOT NULL,
    apellidoMaterno VARCHAR(50),
    fechaNacimiento DATE,
    identificacion VARCHAR(50) UNIQUE,
    RFC VARCHAR(20) UNIQUE,
    puesto VARCHAR(50),
    jefeAsignado INT,
    fechaIngreso DATE,
    sueldoMensual DECIMAL(10,2),
    activo BOOLEAN DEFAULT TRUE,
    fechaBaja DATE,
    FOREIGN KEY (idHotel) REFERENCES Hoteles(idHotel),
    FOREIGN KEY (jefeAsignado) REFERENCES Empleados(idEmpleado)
);

-- Tabla de Restaurantes
CREATE TABLE IF NOT EXISTS Restaurantes (
    idRestaurante INT AUTO_INCREMENT PRIMARY KEY,
    idHotel INT NOT NULL,
    categoria VARCHAR(50) NOT NULL,
    FOREIGN KEY (idHotel) REFERENCES Hoteles(idHotel)
);

-- Tabla de Platillos
CREATE TABLE IF NOT EXISTS Platillos (
    idPlatillo INT AUTO_INCREMENT PRIMARY KEY,
    idRestaurante INT NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (idRestaurante) REFERENCES Restaurantes(idRestaurante)
);

-- Tabla de Consumos en Restaurante
CREATE TABLE IF NOT EXISTS Consumos (
    idConsumo INT AUTO_INCREMENT PRIMARY KEY,
    idReservacion INT NOT NULL,
    idPlatillo INT NOT NULL,
    fechaConsumo DATETIME NOT NULL,
    costo DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (idReservacion) REFERENCES Reservaciones(idReservacion),
    FOREIGN KEY (idPlatillo) REFERENCES Platillos(idPlatillo)
);


-- 1. SP Registro de huésped
DROP PROCEDURE IF EXISTS RegistrarHuesped;
DELIMITER //
CREATE PROCEDURE RegistrarHuesped(
    IN p_nombre VARCHAR(50),
    IN p_apellidoPaterno VARCHAR(50),
    IN p_apellidoMaterno VARCHAR(50),
    IN p_telefono VARCHAR(20),
    IN p_correo VARCHAR(100),
    IN p_identificacion VARCHAR(50),
    IN p_RFC VARCHAR(20),
    IN p_cuentaObligatoria VARCHAR(30),
    IN p_cuentaOpcional VARCHAR(30)
)
BEGIN
    INSERT INTO Clientes(nombre, apellidoPaterno, apellidoMaterno, telefono, correo, identificacion, RFC, cuentaObligatoria, cuentaOpcional)
    VALUES(p_nombre, p_apellidoPaterno, p_apellidoMaterno, p_telefono, p_correo, p_identificacion, p_RFC, p_cuentaObligatoria, p_cuentaOpcional);
END //
DELIMITER ;

-- 2. SP Registro de reservación
DROP PROCEDURE IF EXISTS RegistrarReservacion;
DELIMITER //
CREATE PROCEDURE RegistrarReservacion(
    IN p_idCliente INT,
    IN p_idHabitacion INT,
    IN p_fechaInicio DATE,
    IN p_fechaFin DATE,
    IN p_totalEstadia DECIMAL(10,2),
    IN p_otrosCargos DECIMAL(10,2)
)
BEGIN
    INSERT INTO Reservaciones(idCliente, idHabitacion, fechaInicio, fechaFin, totalEstadia, otrosCargos)
    VALUES(p_idCliente, p_idHabitacion, p_fechaInicio, p_fechaFin, p_totalEstadia, p_otrosCargos);
END //
DELIMITER ;

-- 3. SP Consulta de reservación (por email/RFC y fecha inicio)
DROP PROCEDURE IF EXISTS ConsultarReservacion;
DELIMITER //
CREATE PROCEDURE ConsultarReservacion(
    IN p_email VARCHAR(100),
    IN p_RFC VARCHAR(20),
    IN p_fechaInicio DATE
)
BEGIN
    SELECT r.idReservacion, c.nombre, c.apellidoPaterno, h.nombre AS habitacion, r.fechaInicio, r.fechaFin
    FROM Reservaciones r
    JOIN Clientes c ON r.idCliente = c.idCliente
    JOIN Habitaciones h ON r.idHabitacion = h.idHabitacion
    WHERE (c.correo = p_email OR c.RFC = p_RFC) AND r.fechaInicio = p_fechaInicio;
END //
DELIMITER ;

-- 4. SP Registro de consumo en restaurante
DROP PROCEDURE IF EXISTS RegistrarConsumo;
DELIMITER //
CREATE PROCEDURE RegistrarConsumo(
    IN p_idReservacion INT,
    IN p_idPlatillo INT,
    IN p_fechaConsumo DATETIME,
    IN p_costo DECIMAL(10,2)
)
BEGIN
    INSERT INTO Consumos(idReservacion, idPlatillo, fechaConsumo, costo)
    VALUES(p_idReservacion, p_idPlatillo, p_fechaConsumo, p_costo);
END //
DELIMITER ;

-- 5. SP Consulta de cuenta de huésped en restaurante
DROP PROCEDURE IF EXISTS ConsultaCuentaRestaurante;
DELIMITER //
CREATE PROCEDURE ConsultaCuentaRestaurante(
    IN p_idHabitacion INT
)
BEGIN
    SELECT p.nombre AS NombrePlatillo, p.precio, c.fechaConsumo
    FROM Consumos c
    JOIN Platillos p ON c.idPlatillo = p.idPlatillo
    JOIN Reservaciones r ON c.idReservacion = r.idReservacion
    WHERE r.idHabitacion = p_idHabitacion;
END //
DELIMITER ;

-- 6. FN Calcular total de cuenta (habitación + restaurante)
DROP FUNCTION IF EXISTS TotalCuenta;
DELIMITER //
CREATE FUNCTION TotalCuenta(p_idReservacion INT)
RETURNS DECIMAL(10,2)
BEGIN
    DECLARE total DECIMAL(10,2);
    DECLARE totalConsumos DECIMAL(10,2);

    SELECT IFNULL(SUM(costo),0) INTO totalConsumos
    FROM Consumos WHERE idReservacion = p_idReservacion;

    SELECT (totalEstadia + otrosCargos) INTO total
    FROM Reservaciones WHERE idReservacion = p_idReservacion;

    RETURN total + totalConsumos;
END //
DELIMITER ;

-- 7. SP Listado de reservaciones entre dos fechas
DROP PROCEDURE IF EXISTS ListadoReservaciones;
DELIMITER //
CREATE PROCEDURE ListadoReservaciones(
    IN p_fechaInicio DATE,
    IN p_fechaFin DATE
)
BEGIN
    SELECT c.nombre AS NombreHuesped, h.nombre AS NumHabitacion, r.checkIn, r.checkOut, TotalCuenta(r.idReservacion) AS TotalCuenta
    FROM Reservaciones r
    JOIN Clientes c ON r.idCliente = c.idCliente
    JOIN Habitaciones h ON r.idHabitacion = h.idHabitacion
    WHERE r.checkOut BETWEEN p_fechaInicio AND p_fechaFin;
END //
DELIMITER ;

-- 8. SP Listado de habitaciones disponibles
DROP PROCEDURE IF EXISTS HabitacionesDisponibles;
DELIMITER //
CREATE PROCEDURE HabitacionesDisponibles()
BEGIN
    SELECT h.idHabitacion, h.nombre, h.precioNoche
    FROM Habitaciones h
    WHERE h.estado = 'Desocupada';
END //
DELIMITER ;

INSERT INTO Hoteles(nombre, direccion, telefono) VALUES
('Hotel Centro', 'Av. Principal 123, Monterrey', '8180001111'),
('Hotel Norte', 'Calle Norte 45, Monterrey', '8180002222'),
('Hotel Sur', 'Av. Sur 67, Monterrey', '8180003333'),
('Hotel Este', 'Calle Este 89, Monterrey', '8180004444'),
('Hotel Oeste', 'Av. Oeste 12, Monterrey', '8180005555'),
('Hotel Playa', 'Carretera Costera 101, Cancún', '9980006666'),
('Hotel Bosque', 'Camino Verde 202, Guadalajara', '3330007777'),
('Hotel Montaña', 'Ruta Sierra 303, Monterrey', '8180008888');

-- Inserts de Restaurantes (5 ejemplos)
INSERT INTO Restaurantes(idHotel, categoria) VALUES
(1, 'Mexicana'),
(2, 'Italiana'),
(3, 'Japonesa'),
(4, 'Española'),
(5, 'Internacional');



-- Inserts de Habitaciones (30)
INSERT INTO Habitaciones(idHotel, nombre, capacidadMax, precioNoche, estado) VALUES
-- Hotel 1
(1, '101', 2, 1200, 'Desocupada'),
(1, '102', 4, 1800, 'Ocupada'),
(1, '103', 2, 1300, 'Desocupada'),
(1, '104', 3, 1500, 'Desocupada'),

-- Hotel 2
(2, '201', 2, 1000, 'Desocupada'),
(2, '202', 3, 1400, 'Ocupada'),
(2, '203', 2, 1100, 'Desocupada'),
(2, '204', 4, 1600, 'Desocupada'),

-- Hotel 3
(3, '301', 2, 1100, 'Desocupada'),
(3, '302', 4, 2000, 'Ocupada'),
(3, '303', 3, 1500, 'Desocupada'),
(3, '304', 2, 1200, 'Desocupada'),

-- Hotel 4
(4, '401', 2, 1300, 'Desocupada'),
(4, '402', 3, 1600, 'Ocupada'),
(4, '403', 2, 1400, 'Desocupada'),
(4, '404', 4, 1900, 'Desocupada'),

-- Hotel 5
(5, '501', 2, 1400, 'Desocupada'),
(5, '502', 4, 2100, 'Ocupada'),
(5, '503', 2, 1500, 'Desocupada'),
(5, '504', 3, 1700, 'Desocupada'),

-- Hotel 6
(6, '601', 2, 2000, 'Desocupada'),
(6, '602', 3, 2500, 'Ocupada'),
(6, '603', 2, 2100, 'Desocupada'),
(6, '604', 4, 2600, 'Desocupada'),

-- Hotel 7
(7, '701', 2, 1700, 'Desocupada'),
(7, '702', 4, 2200, 'Ocupada'),
(7, '703', 2, 1800, 'Desocupada'),
(7, '704', 3, 2000, 'Desocupada'),

-- Hotel 8
(8, '801', 2, 1500, 'Desocupada'),
(8, '802', 3, 1800, 'Ocupada'),
(8, '803', 2, 1600, 'Desocupada'),
(8, '804', 4, 1900, 'Desocupada');


-- Inserts de Platillos (10)
INSERT INTO Platillos(idRestaurante, nombre, precio) VALUES
(1, 'Tacos al Pastor', 120),
(1, 'Enchiladas Verdes', 150),
(2, 'Pizza Margarita', 200),
(2, 'Lasagna', 250),
(3, 'Sushi Roll', 180),
(3, 'Ramen', 220),
(4, 'Paella', 300),
(4, 'Gazpacho', 150),
(5, 'Hamburguesa Gourmet', 180),
(5, 'Filete de Res', 350);

TRUNCATE TABLE Empleados;
-- Inserts de Empleados (20)
INSERT INTO Empleados(idHotel, nombre, apellidoPaterno, apellidoMaterno, fechaNacimiento, identificacion, RFC, puesto, fechaIngreso, sueldoMensual, activo)
VALUES
(1, 'Juan', 'Pérez', 'López', '1990-05-12', 'ID001', 'RFC001', 'Recepcionista', '2020-01-01', 12000, TRUE),
(1, 'María', 'García', 'Hernández', '1985-07-20', 'ID002', 'RFC002', 'Gerente', '2019-03-15', 25000, TRUE),
(2, 'Carlos', 'Ramírez', 'Martínez', '1992-09-10', 'ID003', 'RFC003', 'Cocinero', '2021-06-01', 15000, TRUE),
(2, 'Ana', 'Torres', 'Sánchez', '1995-11-05', 'ID004', 'RFC004', 'Mesera', '2022-02-10', 10000, TRUE),
(3, 'Luis', 'Fernández', 'Gómez', '1988-03-30', 'ID005', 'RFC005', 'Recepcionista', '2020-07-01', 12000, TRUE),
(3, 'Sofía', 'Morales', 'Díaz', '1993-12-25', 'ID006', 'RFC006', 'Gerente', '2018-09-01', 26000, TRUE),
(4, 'Miguel', 'Castro', 'Ruiz', '1991-01-15', 'ID007', 'RFC007', 'Cocinero', '2021-04-01', 15000, TRUE),
(4, 'Laura', 'Jiménez', 'Vega', '1996-08-18', 'ID008', 'RFC008', 'Mesera', '2022-05-01', 10000, TRUE),
(5, 'Pedro', 'Martínez', 'Flores', '1987-02-14', 'ID009', 'RFC009', 'Recepcionista', '2019-11-01', 12000, TRUE),
(5, 'Lucía', 'Hernández', 'Ortiz', '1994-06-22', 'ID010', 'RFC010', 'Gerente', '2017-01-01', 27000, TRUE),
(6, 'Diego', 'Vázquez', 'Ramos', '1990-10-10', 'ID011', 'RFC011', 'Cocinero', '2021-08-01', 15000, TRUE),
(6, 'Valeria', 'Cruz', 'Mendoza', '1997-04-04', 'ID012', 'RFC012', 'Mesera', '2022-09-01', 10000, TRUE),
(7, 'Andrés', 'Navarro', 'Silva', '1989-05-05', 'ID013', 'RFC013', 'Recepcionista', '2020-12-01', 12000, TRUE),
(7, 'Camila', 'Reyes', 'Paredes', '1995-07-07', 'ID014', 'RFC014', 'Gerente', '2018-02-01', 28000, TRUE),
(8, 'Jorge', 'Luna', 'Campos', '1992-09-09', 'ID015', 'RFC015', 'Cocinero', '2021-10-01', 15000, TRUE),
(8, 'Isabella', 'Molina', 'Aguilar', '1998-11-11', 'ID016', 'RFC016', 'Mesera', '2022-11-01', 10000, TRUE),
(1, 'Ricardo', 'Salinas', 'Peña', '1986-12-12', 'ID017', 'RFC017', 'Recepcionista', '2019-05-01', 12000, TRUE),
(2, 'Fernanda', 'Domínguez', 'Bravo', '1993-03-03', 'ID018', 'RFC018', 'Gerente', '2017-07-01', 29000, TRUE),
(3, 'Hugo', 'Santos', 'León', '1991-01-01', 'ID019', 'RFC019', 'Cocinero', '2021-01-01', 15000, TRUE),
(4, 'Paola', 'Ríos', 'Carrillo', '1996-06-06', 'ID020', 'RFC020', 'Mesera', '2022-06-01', 10000, TRUE);


-- Mostrar todos los registros de Hoteles
SHOW TABLES;

-- Ver estructura de una tabla
DESCRIBE Hoteles;

-- Consultar todos los registros de una tabla
SELECT * FROM Hoteles;
SELECT * FROM Restaurantes;
SELECT * FROM Platillos;
SELECT * FROM Habitaciones;
SELECT * FROM Clientes;
SELECT * FROM Reservaciones;
SELECT * FROM Empleados;
SELECT * FROM Consumos;
