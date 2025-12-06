CREATE DATABASE ReservaBasico;
USE ReservaBasico;

CREATE TABLE Clientes (
    Id_Cliente VARCHAR(30) PRIMARY KEY NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Telefono VARCHAR(15) NOT NULL,
    Correo VARCHAR(100) NOT NULL
);

CREATE TABLE Medicos (
    Id_Medico VARCHAR(30) PRIMARY KEY NOT NULL,
    Nombre VARCHAR(100) NOT NULL,
    Apellido VARCHAR(100) NOT NULL,
    Especialidad VARCHAR(100) NOT NULL
);

CREATE TABLE Servicios (
    Id_Servicio VARCHAR(30) PRIMARY KEY NOT NULL,
    Nombre_servicio VARCHAR(100) NOT NULL,
    Duracion_minutos INT NOT NULL CHECK (duracion_minutos > 0) NOT NULL,
    Costo DECIMAL(10, 2) DEFAULT 0.00 NOT NULL
);

CREATE TABLE Reservas (
    Id_Reserva VARCHAR(30) PRIMARY KEY NOT NULL,
    Id_Cliente VARCHAR(30) NOT NULL,
    Id_Medico VARCHAR(30) NOT NULL,
    Id_Servicio VARCHAR(30) NOT NULL,
    Fecha_Hora_Inicio DATETIME NOT NULL,
    Fecha_Hora_Fin DATETIME NOT NULL,
    Estado ENUM('PENDIENTE', 'CONFIRMADA', 'CANCELADA') DEFAULT 'PENDIENTE' NOT NULL,
    
    FOREIGN KEY (Id_Cliente) REFERENCES Clientes(Id_Cliente),
    FOREIGN KEY (Id_Medico) REFERENCES Medicos(Id_Medico),
    FOREIGN KEY (Id_Servicio) REFERENCES Servicios(Id_Servicio)
);

DELIMITER //

CREATE FUNCTION fn_verificar_solapamiento_medico (
    p_Id_Medico VARCHAR(10),
    p_Hora_Inicio DATETIME,
    p_Hora_Fin DATETIME
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_Conflicto_Encontrado INT DEFAULT 0;

    SELECT COUNT(*) INTO v_Conflicto_Encontrado
    FROM Reservas
    WHERE Id_medico = p_id_medico
      AND Estado IN ('PENDIENTE', 'CONFIRMADA')
      AND p_hora_inicio < Fecha_Hora_Fin
      AND p_hora_fin > Fecha_Hora_Inicio;
    RETURN v_conflicto_encontrado;
END //

CREATE PROCEDURE sp_programar_cita (
    IN p_Id_Cliente VARCHAR(10),
    IN p_Id_Medico VARCHAR(10),
    IN p_Id_Servicio VARCHAR(10),
    IN p_Hora_Inicio DATETIME,
    OUT p_Mensaje VARCHAR(255)
)
BEGIN
    DECLARE v_Duracion INT;
    DECLARE v_Hora_Fin DATETIME;
    DECLARE v_Conflicto INT;
    DECLARE v_Id_Reserva_nuevo VARCHAR(30);
    
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SET p_mensaje = 'ERROR: Fallo en la inserción o datos inválidos (Cliente/Médico/Servicio no existe).';
        ROLLBACK;
    END;
    START TRANSACTION;
	
    SELECT Duracion_minutos INTO v_duracion
    FROM Servicios WHERE Id_servicio = p_id_servicio;

    SET v_hora_fin = DATE_ADD(p_hora_inicio, INTERVAL v_duracion MINUTE);
    SELECT fn_verificar_solapamiento_medico(p_id_medico, p_hora_inicio, v_hora_fin) INTO v_conflicto;
    IF v_conflicto > 0 THEN
        SET p_mensaje = 'ERROR: El médico ya está ocupado en el horario solicitado.';
        ROLLBACK;
    ELSE
        SET v_id_reserva_nuevo = CONCAT('RES', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'));
        
        
        INSERT INTO Reservas (Id_Reserva, Id_Cliente, Id_medico, Id_Servicio, Fecha_Hora_Inicio, Fecha_Hora_Fin, Estado)
        VALUES (v_id_reserva_nuevo, p_id_cliente, p_id_medico, p_id_servicio, p_hora_inicio, v_hora_fin, 'CONFIRMADA');
        
        SET p_mensaje = CONCAT('ÉXITO: Cita ', v_id_reserva_nuevo, ' programada correctamente. Duración: ', v_duracion, ' min.');
        COMMIT;
    END IF;
END //
DELIMITER ;