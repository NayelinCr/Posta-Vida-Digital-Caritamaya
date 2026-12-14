CREATE DATABASE IF NOT EXISTS posta_vida_digital CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE posta_vida_digital;
SET NAMES utf8mb4;
CREATE TABLE personal_salud (
 personal_id INT AUTO_INCREMENT PRIMARY KEY, dni CHAR(8) UNIQUE NOT NULL, nombres VARCHAR(100) NOT NULL,
 apellidos VARCHAR(120) NOT NULL, usuario VARCHAR(40) UNIQUE NOT NULL, colegiatura VARCHAR(30) NULL,
 rol ENUM('ADMIN','MEDICO','ENFERMERA','OBSTETRA','ODONTOLOGO','PEDIATRA','FARMACIA','ESTADISTICA') NOT NULL,
 password_hash VARCHAR(255) NOT NULL, activo TINYINT(1) NOT NULL DEFAULT 1, creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE paciente (
 paciente_id INT AUTO_INCREMENT PRIMARY KEY, dni CHAR(8) UNIQUE NOT NULL, nombres VARCHAR(100) NOT NULL, apellidos VARCHAR(120) NOT NULL,
 fecha_nacimiento DATE NOT NULL, sexo ENUM('Masculino','Femenino','Otro') NOT NULL, comunidad ENUM('Caritamaya','Tantamaco','Ccoccosani','Thunco','Culta') NOT NULL,
 sisfoh ENUM('Pobre Extremo','Pobre','No Pobre') NOT NULL DEFAULT 'No Pobre', telefono VARCHAR(20), direccion VARCHAR(180), creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CHECK (dni REGEXP '^[0-9]{8}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE cita (
 cita_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_cita DATE NOT NULL, hora_cita TIME NOT NULL,
 especialidad VARCHAR(80) NOT NULL, motivo VARCHAR(255), estado ENUM('PROGRAMADA','ATENDIDA','CANCELADA') NOT NULL DEFAULT 'PROGRAMADA',
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id), INDEX(fecha_cita,estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE triaje (
 triaje_id INT AUTO_INCREMENT PRIMARY KEY, cita_id INT NOT NULL, paciente_id INT NOT NULL, personal_id INT NOT NULL,
 peso DECIMAL(5,2), talla DECIMAL(4,2), imc DECIMAL(5,2) GENERATED ALWAYS AS (IF(peso IS NOT NULL AND talla>0,peso/(talla*talla),NULL)) STORED,
 temperatura DECIMAL(4,1), presion_arterial VARCHAR(15), frecuencia_cardiaca SMALLINT, saturacion_o2 TINYINT,
 nivel_prioridad ENUM('ROJO - Emergencia','AMARILLO - Urgencia','VERDE - Estándar') NOT NULL,
 observaciones TEXT, estado_atencion VARCHAR(40) NOT NULL DEFAULT 'PENDIENTE', creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY(cita_id) REFERENCES cita(cita_id), FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE consulta_medica (
 consulta_id INT AUTO_INCREMENT PRIMARY KEY, triaje_id INT NOT NULL, paciente_id INT NOT NULL, personal_id INT NOT NULL,
 fecha_consulta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, codigo_cie10 VARCHAR(12), tipo_diagnostico ENUM('P','D','R') NOT NULL,
 diagnostico TEXT NOT NULL, tratamiento TEXT, FOREIGN KEY(triaje_id) REFERENCES triaje(triaje_id),
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE medicamento (
 medicamento_id INT AUTO_INCREMENT PRIMARY KEY, codigo_med VARCHAR(30) UNIQUE NOT NULL, nombre VARCHAR(120) NOT NULL,
 presentacion VARCHAR(100) NOT NULL, lote VARCHAR(50) NOT NULL, fecha_vencimiento DATE NOT NULL,
 stock_actual INT NOT NULL DEFAULT 0, stock_minimo INT NOT NULL DEFAULT 0, CHECK(stock_actual>=0), CHECK(stock_minimo>=0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE vacuna (
 vacuna_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, nombre VARCHAR(100) NOT NULL,
 dosis VARCHAR(40) NOT NULL, lote VARCHAR(50) NOT NULL, fecha_aplicacion DATE NOT NULL, proxima_cita DATE NULL,
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE cred (
 cred_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_control DATE NOT NULL,
 perimetro_cefalico DECIMAL(5,2), ganancia_peso DECIMAL(5,2), ganancia_talla DECIMAL(5,2), suplementacion VARCHAR(120),
 observaciones TEXT, FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE obstetricia (
 obstetricia_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_control DATE NOT NULL,
 semanas_gestacion TINYINT, riesgo_obstetrico VARCHAR(80), fecha_probable_parto DATE, observaciones TEXT,
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE odontologia (
 odontologia_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_atencion DATE NOT NULL,
 odontograma TEXT, fluorizacion TINYINT(1) DEFAULT 0, curaciones SMALLINT DEFAULT 0, extracciones SMALLINT DEFAULT 0, observaciones TEXT,
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE pediatria (
 pediatria_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_atencion DATE NOT NULL,
 tipo_infeccion ENUM('IRA','EDA','OTRA') NOT NULL, signos TEXT, manejo TEXT, referencia_requerida TINYINT(1) DEFAULT 0,
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE emergencia (
 emergencia_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_emergencia DATETIME DEFAULT CURRENT_TIMESTAMP,
 nivel VARCHAR(40) NOT NULL, descripcion TEXT NOT NULL, estado VARCHAR(40) DEFAULT 'EN EVALUACION',
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE referencia (
 referencia_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NOT NULL, personal_id INT NOT NULL, fecha_referencia DATETIME DEFAULT CURRENT_TIMESTAMP,
 hospital_destino VARCHAR(160) NOT NULL DEFAULT 'Hospital Regional Manuel Núñez Butrón', motivo TEXT NOT NULL, unidad_movil VARCHAR(100),
 estado VARCHAR(40) DEFAULT 'EMITIDA', contrarreferencia TEXT,
 FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE extramural (
 extramural_id INT AUTO_INCREMENT PRIMARY KEY, paciente_id INT NULL, personal_id INT NOT NULL, comunidad ENUM('Caritamaya','Tantamaco','Ccoccosani','Thunco','Culta') NOT NULL,
 fecha_visita DATE NOT NULL, motivo VARCHAR(180), resultado TEXT, FOREIGN KEY(paciente_id) REFERENCES paciente(paciente_id), FOREIGN KEY(personal_id) REFERENCES personal_salud(personal_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
CREATE TABLE auditoria_iso27001 (
 auditoria_id BIGINT AUTO_INCREMENT PRIMARY KEY, personal_id INT NULL, usuario VARCHAR(60), tabla_afectada VARCHAR(64) NOT NULL,
 accion ENUM('INSERT','UPDATE','DELETE','LOGIN_OK','LOGIN_FAIL','LOGOUT','BACKUP','SYNC') NOT NULL,
 registro_id VARCHAR(80), descripcion TEXT, ip VARCHAR(45), fecha_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 INDEX(fecha_evento), INDEX(tabla_afectada,accion)
 ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
DROP TRIGGER IF EXISTS paciente_ai; DROP TRIGGER IF EXISTS paciente_au; DROP TRIGGER IF EXISTS paciente_ad;
DROP TRIGGER IF EXISTS triaje_ai; DROP TRIGGER IF EXISTS triaje_au; DROP TRIGGER IF EXISTS triaje_ad;
DROP TRIGGER IF EXISTS consulta_ai; DROP TRIGGER IF EXISTS consulta_au; DROP TRIGGER IF EXISTS consulta_ad;
DROP TRIGGER IF EXISTS medicamento_ai; DROP TRIGGER IF EXISTS medicamento_au; DROP TRIGGER IF EXISTS medicamento_ad;
DROP PROCEDURE IF EXISTS auditar_fila;
DROP TRIGGER IF EXISTS auditoria_bu; DROP TRIGGER IF EXISTS auditoria_bd;
DELIMITER $$
CREATE TRIGGER auditoria_bu BEFORE UPDATE ON auditoria_iso27001 FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La bitacora de auditoria es append-only'; END$$
CREATE TRIGGER auditoria_bd BEFORE DELETE ON auditoria_iso27001 FOR EACH ROW
BEGIN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='La bitacora de auditoria es append-only'; END$$
CREATE PROCEDURE auditar_fila(IN p_tabla VARCHAR(64),IN p_accion VARCHAR(10),IN p_id VARCHAR(80),IN p_desc TEXT)
BEGIN INSERT INTO auditoria_iso27001(usuario,tabla_afectada,accion,registro_id,descripcion,ip)
 VALUES(COALESCE(@app_usuario,'sistema'),p_tabla,p_accion,p_id,p_desc,COALESCE(@app_ip,'local')); END$$
CREATE TRIGGER paciente_ai AFTER INSERT ON paciente FOR EACH ROW BEGIN CALL auditar_fila('paciente','INSERT',NEW.paciente_id,'Alta de paciente'); END$$
CREATE TRIGGER paciente_au AFTER UPDATE ON paciente FOR EACH ROW BEGIN CALL auditar_fila('paciente','UPDATE',NEW.paciente_id,'Actualización de paciente'); END$$
CREATE TRIGGER paciente_ad AFTER DELETE ON paciente FOR EACH ROW BEGIN CALL auditar_fila('paciente','DELETE',OLD.paciente_id,'Baja de paciente'); END$$
CREATE TRIGGER triaje_ai AFTER INSERT ON triaje FOR EACH ROW BEGIN CALL auditar_fila('triaje','INSERT',NEW.triaje_id,'Registro de triaje'); END$$
CREATE TRIGGER triaje_au AFTER UPDATE ON triaje FOR EACH ROW BEGIN CALL auditar_fila('triaje','UPDATE',NEW.triaje_id,'Actualización de triaje'); END$$
CREATE TRIGGER triaje_ad AFTER DELETE ON triaje FOR EACH ROW BEGIN CALL auditar_fila('triaje','DELETE',OLD.triaje_id,'Baja de triaje'); END$$
CREATE TRIGGER consulta_ai AFTER INSERT ON consulta_medica FOR EACH ROW BEGIN CALL auditar_fila('consulta_medica','INSERT',NEW.consulta_id,'Consulta médica'); END$$
CREATE TRIGGER consulta_au AFTER UPDATE ON consulta_medica FOR EACH ROW BEGIN CALL auditar_fila('consulta_medica','UPDATE',NEW.consulta_id,'Actualización de consulta'); END$$
CREATE TRIGGER consulta_ad AFTER DELETE ON consulta_medica FOR EACH ROW BEGIN CALL auditar_fila('consulta_medica','DELETE',OLD.consulta_id,'Baja de consulta'); END$$
CREATE TRIGGER medicamento_ai AFTER INSERT ON medicamento FOR EACH ROW BEGIN CALL auditar_fila('medicamento','INSERT',NEW.medicamento_id,'Alta de medicamento'); END$$
CREATE TRIGGER medicamento_au AFTER UPDATE ON medicamento FOR EACH ROW BEGIN CALL auditar_fila('medicamento','UPDATE',NEW.medicamento_id,'Movimiento/actualización de stock'); END$$
CREATE TRIGGER medicamento_ad AFTER DELETE ON medicamento FOR EACH ROW BEGIN CALL auditar_fila('medicamento','DELETE',OLD.medicamento_id,'Baja de medicamento'); END$$
DELIMITER ;
CREATE VIEW vw_reporte_his_minsa AS
 SELECT cm.fecha_consulta,p.paciente_id,p.dni,CONCAT(p.apellidos,', ',p.nombres) paciente,p.sexo,p.fecha_nacimiento,p.comunidad,p.sisfoh,
 t.nivel_prioridad,cm.codigo_cie10,cm.tipo_diagnostico,cm.diagnostico,
 CONCAT(ps.apellidos,', ',ps.nombres) medico_tratante
 FROM consulta_medica cm JOIN paciente p ON p.paciente_id=cm.paciente_id
 JOIN triaje t ON t.triaje_id=cm.triaje_id JOIN cita c ON c.cita_id=t.cita_id
 JOIN personal_salud ps ON ps.personal_id=cm.personal_id;
INSERT INTO personal_salud(dni,nombres,apellidos,usuario,colegiatura,rol,password_hash) VALUES
('70000001','Elena Marisol','Quispe Mamani','admin',NULL,'ADMIN','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000002','Hugo Alberto','Condori Apaza','medico01','CMP-DEMO-001','MEDICO','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000003','Rosa Luz','Ticona Choque','enfermera01','CEP-DEMO-001','ENFERMERA','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000004','Mario Félix','Ccopa Huallpa','farmacia01',NULL,'FARMACIA','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000005','María Elena','Apaza Ticona','obstetra01','COP-DEMO-001','OBSTETRA','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000006','David','Choquehuanca Quispe','odontologo01','COP-DEMO-002','ODONTOLOGO','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000007','Julia','Huallpa Mamani','pediatra01','CMP-DEMO-002','PEDIATRA','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC'),
('70000008','Teófilo','Ccopa Condori','estadistica01',NULL,'ESTADISTICA','$2y$12$gaxPsR8uC5ZKeXVWRIpocultHZWyy4I7z0KdY54kPp3oenQQ1RpNC');
INSERT INTO paciente(dni,nombres,apellidos,fecha_nacimiento,sexo,comunidad,sisfoh,telefono) VALUES
('71000001','Rufina','Mamani Quispe','1988-04-12','Femenino','Caritamaya','Pobre','900000001'),
('71000002','Valerio','Apaza Condori','1975-09-21','Masculino','Tantamaco','Pobre Extremo','900000002'),
('71000003','Teodora','Choquehuanca Ticona','1996-02-08','Femenino','Ccoccosani','Pobre','900000003'),
('71000004','Eusebio','Huallpa Ccopa','1962-11-30','Masculino','Thunco','Pobre Extremo','900000004'),
('71000005','Nélida','Quispe Choque','2019-06-17','Femenino','Culta','Pobre','900000005');
INSERT INTO cita(paciente_id,personal_id,fecha_cita,hora_cita,especialidad,motivo,estado) VALUES
(1,2,CURDATE(),'08:00:00','Medicina general','Control de salud','ATENDIDA'),
(2,2,CURDATE(),'08:30:00','Medicina general','Síntomas respiratorios','ATENDIDA'),
(5,3,CURDATE(),'09:00:00','Pediatría','Control infantil','PROGRAMADA'),
(3,5,DATE_ADD(CURDATE(),INTERVAL 1 DAY),'10:00:00','Obstetricia','Control prenatal','PROGRAMADA');
INSERT INTO triaje(cita_id,paciente_id,personal_id,peso,talla,temperatura,presion_arterial,frecuencia_cardiaca,saturacion_o2,nivel_prioridad,observaciones,estado_atencion) VALUES
(1,1,3,62.5,1.55,36.7,'118/76',78,92,'VERDE - Estándar','Registro demostrativo de signos estables','ATENDIDO'),
(2,2,3,70.0,1.62,38.1,'126/82',110,87,'AMARILLO - Urgencia','Registro demostrativo; requiere valoración','ATENDIDO'),
(3,5,3,18.2,1.05,36.8,'',92,94,'VERDE - Estándar','Control pediátrico demostrativo','PENDIENTE');
INSERT INTO consulta_medica(triaje_id,paciente_id,personal_id,codigo_cie10,tipo_diagnostico,diagnostico,tratamiento) VALUES
(1,1,2,'I10','D','Hipertensión esencial (primaria) — registro demostrativo','Control clínico según evaluación profesional.'),
(2,2,2,'J06.9','P','Infección aguda de vías respiratorias superiores — registro demostrativo','Manejo según evaluación profesional y seguimiento.');

INSERT INTO medicamento(codigo_med,nombre,presentacion,lote,fecha_vencimiento,stock_actual,stock_minimo) VALUES
('MED-001','Paracetamol','Tableta 500 mg','LOTE-PAR-26','2028-06-30',500,100),
('MED-002','Amoxicilina','Cápsula 500 mg','LOTE-AMX-26','2027-11-30',180,60),
('MED-003','Ibuprofeno','Tableta 400 mg','LOTE-IBU-26','2027-09-30',120,40),
('MED-004','Sulfato Ferroso','Tableta 300 mg','LOTE-SF-26','2028-01-31',300,80),
('MED-005','Sales de Rehidratación Oral','Sobre','LOTE-SRO-26','2027-08-31',90,30),
('MED-006','Oxígeno Medicinal','Balón medicinal','LOTE-OXI-26','2027-12-31',8,3);
INSERT INTO vacuna(paciente_id,personal_id,nombre,dosis,lote,fecha_aplicacion,proxima_cita) VALUES
(5,3,'Pentavalente','1.ª dosis','PENTA-DEMO','2026-10-10','2026-12-10'),
(5,3,'Neumococo','1.ª dosis','NEUMO-DEMO','2026-10-10','2026-12-10'),
(1,3,'Influenza','Anual','INFLU-DEMO','2026-05-15',NULL);

INSERT INTO cred(paciente_id,personal_id,fecha_control,perimetro_cefalico,ganancia_peso,ganancia_talla,suplementacion,observaciones) VALUES
(5,3,CURDATE(),48.2,0.25,0.8,'Sulfato ferroso','Registro demostrativo CRED; verificar curva de crecimiento.');
INSERT INTO obstetricia(paciente_id,personal_id,fecha_control,semanas_gestacion,riesgo_obstetrico,fecha_probable_parto,observaciones) VALUES
(3,5,CURDATE(),28,'Evaluación pendiente','2027-03-01','Registro demostrativo; requiere validación profesional.');
INSERT INTO pediatria(paciente_id,personal_id,fecha_atencion,tipo_infeccion,signos,manejo,referencia_requerida) VALUES
(5,3,CURDATE(),'IRA','Tos y rinorrea referidas','Evaluación clínica demostrativa',0);
INSERT INTO extramural(paciente_id,personal_id,comunidad,fecha_visita,motivo,resultado) VALUES
(2,3,'Tantamaco',CURDATE(),'Seguimiento domiciliario','Visita demostrativa registrada.');
