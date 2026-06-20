-- phpMyAdmin SQL Dump
-- version 4.8.5
-- https://www.phpmyadmin.net/
--
-- Servidor: 127.0.0.1
-- Tiempo de generación: 22-09-2023 a las 19:34:41
-- Versión del servidor: 10.1.38-MariaDB
-- Versión de PHP: 7.3.2

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
SET AUTOCOMMIT = 0;
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `bd_hc_odontologia`
--

DELIMITER $$
--
-- Procedimientos
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_DISMINUIR_MONTO` (IN `ID` INT, IN `MONTO` DECIMAL(10,2), IN `SALDO` DECIMAL(10,2), IN `SALDOANTERIOR` DECIMAL(10,2))  BEGIN
DECLARE CANTIDAD INT;
INSERT INTO pagos(fechar_regis,monto_pago,precio_pactado_id,saldo,saldoanterior) VALUES(CURDATE(),MONTO,ID,SALDO,SALDOANTERIOR);
SELECT LAST_INSERT_ID();
SET @CANTIDAD:=(SELECT COUNT(*)FROM precio_pactado where id_precio_pactado=ID and saldo_pendiente=0);
IF @CANTIDAD>0 THEN
UPDATE precio_pactado pp INNER JOIN pagos p ON pp.id_precio_pactado = p.precio_pactado_id
SET pp.saldo_pendiente = pp.saldo_pendiente - MONTO
WHERE pp.id_precio_pactado=ID;
SELECT LAST_INSERT_ID();
ELSE
UPDATE precio_pactado pp INNER JOIN pagos p ON pp.id_precio_pactado = p.precio_pactado_id
SET pp.saldo_pendiente = pp.saldo_pendiente - MONTO
WHERE pp.id_precio_pactado=ID;
UPDATE precio_pactado 
SET estado='CANCELADO'
WHERE saldo_pendiente=0;
SELECT LAST_INSERT_ID();
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_EDITAR_CONSULTA` (IN `ID` INT, IN `DESCRIPCION` VARCHAR(255), IN `DIAGNOSTICO1` VARCHAR(255), IN `DIAGNOSTICO2` VARCHAR(255))  UPDATE consulta SET
consulta_descripcion=DESCRIPCION,
consulta_diagnostico_presuntivo=DIAGNOSTICO1,
consulta_diagnostico_definitivo=DIAGNOSTICO2
where consulta_id=ID$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_EDITAR_GASTO` (IN `ID` INT, IN `TIPO` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255), IN `CANTIDAD` INT, IN `MONTO` DECIMAL(10,2))  UPDATE gasto SET
tipo_gasto=TIPO,
gasto=DESCRIPCION,
gasto_cantidad=CANTIDAD,
gasto_monto=MONTO
where id_gasto=ID$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_EDITAR_HC` (IN `IDHISTORIA` INT, IN `OCUPACION` VARCHAR(255), IN `ESTADOCIVIL` VARCHAR(10), IN `RAZA` VARCHAR(25), IN `GRADO_INSTRUCCION` VARCHAR(25), IN `RELIGION` VARCHAR(25), IN `LUGARPROCEDENCIA` VARCHAR(255), IN `NOMBREACOMPAÑANTE` VARCHAR(255), IN `ENFERMEDADACTUAL` VARCHAR(255), IN `SINTOMASPRINCIPALES` VARCHAR(255), IN `FUNCIONESBIOLOGICAS` VARCHAR(255), IN `ANTECEDENTES` VARCHAR(255), `ANTECEDENTESFAMILIARES` VARCHAR(255), IN `TIPOENFERMEDAD` VARCHAR(255), IN `RELATOCRONOLOGICO` VARCHAR(255), IN `ANTECEDENTESPERSONALES` VARCHAR(255), IN `PRESIONARTERIAL` VARCHAR(10), IN `FRECUENCIACARDIACA` VARCHAR(10), IN `FRECUENCIARESPIRATORIA` VARCHAR(10), IN `PULSO` VARCHAR(10), IN `TEMPERATURA` VARCHAR(10), IN `DESCRIPCIONEXAMEN` TEXT, IN `HILODENTAL` CHAR(2), IN `PIEZADENTAL` CHAR(2), IN `MALOLORSABOR` CHAR(2))  UPDATE historia SET ocupacion=OCUPACION,estado_civil=ESTADOCIVIL,Raza=RAZA,grado_instruccion=GRADO_INSTRUCCION,religion=RELIGION,lugar_procedencia=LUGARPROCEDENCIA,nombre_ape_acompañante=NOMBREACOMPAÑANTE,enfermedad_actual=ENFERMEDADACTUAL,sig_sintomas_principales=SINTOMASPRINCIPALES,funciones_biologicas=FUNCIONESBIOLOGICAS,antecedentes=ANTECEDENTES,antecedentes_familiares=ANTECEDENTESFAMILIARES,tipo_de_enfermedad=TIPOENFERMEDAD,relato_cronologico=RELATOCRONOLOGICO,antecedentes_personales=ANTECEDENTESPERSONALES,presion_arterial=PRESIONARTERIAL,frecuencia_cardiaca=FRECUENCIACARDIACA,frecuencia_respiratoria=FRECUENCIARESPIRATORIA,pulso=PULSO,temperatura=TEMPERATURA,descripcion_examen=DESCRIPCIONEXAMEN,hilo_dental=HILODENTAL,dolor_pieza_dental=PIEZADENTAL,mal_olor_sabor=MALOLORSABOR,historia_fechamodificacion=CURDATE() where historia_id=IDHISTORIA$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_EDITAR_PAGO` (IN `IDPAGO` INT, IN `IDPACIENTE` INT, IN `MONTO` DECIMAL(10,2), IN `DESCRIPCION` VARCHAR(500))  UPDATE precio_pactado SET monto=MONTO, saldo_pendiente=MONTO,id_paciente=IDPACIENTE,descripcion=DESCRIPCION where id_precio_pactado=IDPAGO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_ELIMINAR_FUA` (IN `ID` INT)  BEGIN
DECLARE fecha DATE;
DECLARE IDCONSULTA INT;
DECLARE monto decimal(10,2);

set @fecha:=(SELECT fecharegis_fua
FROM 	fua WHERE id_fua=(SELECT MAX(id_fua) FROM fua ));

set @idpaciente:=(SELECT pacientes.paciente_id FROM pacientes
INNER JOIN citas ON pacientes.paciente_id = citas.id_paciente
INNER JOIN consulta ON citas.cita_id = consulta.cita_id
INNER JOIN fua ON consulta.consulta_id = fua.id_consulta 
WHERE id_fua=(SELECT MAX(id_fua) FROM fua));

SET @IDCONSULTA :=(SELECT id_consulta FROM fua WHERE id_fua =ID);
DELETE FROM detalle_tratamiento where fua_id =ID;
DELETE FROM controles where fua_id =ID;
delete from fua where id_fua=ID;
delete from tbl_odontograma_paciente where id_consulta=@IDCONSULTA;
delete from tbl_odontograma_pacientefinal where id_consulta=@IDCONSULTA;
delete from precio_pactado where id_paciente=@idpaciente and fecha_registro= @fecha;


END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_ELIMINAR_PACIENTE` (IN `IDPACIENTE` INT)  DELETE FROM pacientes WHERE paciente_id=IDPACIENTE$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_ELIMINAR_USUARIO` (IN `IDUSUARIO` INT)  DELETE FROM usuario WHERE usuario_id=IDUSUARIO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_INTENTO_USUARIO` (IN `USUARIO` VARCHAR(50))  BEGIN
DECLARE INTENTO INT;
SET @INTENTO:=(SELECT usu_intento FROM usuario WHERE usuario_usu =USUARIO);
IF @INTENTO=2 THEN
SELECT @INTENTO;
ELSE
UPDATE usuario set usu_intento=@INTENTO+1 WHERE usuario_usu=USUARIO;
SELECT @INTENTO;

END IF;

END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_CITA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
c.cita_id,cita_nroatencion,
c.fecha_cita,
DATE_FORMAT(fecha_cita, "%d-%m-%Y")as fecha,
c.hora_cita,
p.paciente_id,
cita_estado,
id_paciente,
concat_ws(' ',p.nombres_paci,p.apellidos_paci) as paciente,
c.medico_id,
cita_descripcion,
concat_ws(' ',m.medico_nombre,m.medico_apellidos)as medico 
FROM citas as c 
inner join pacientes as p on c.id_paciente=p.paciente_id
inner join medico as m on c.medico_id=m.medico_id
WHERE fecha_cita BETWEEN FECHAINICIO AND FECHAFIN
ORDER BY fecha_cita;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_COMBO_MEDICO` ()  SELECT medico_id,concat_ws(' ',medico_nombre,medico_apellidos) FROM medico$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_COMBO_PACIENTE` ()  SELECT paciente_id,concat_ws(' ',nombres_paci,apellidos_paci)as paciente FROM pacientes$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_COMBO_PACIENTES` ()  SELECT paciente_id,concat_ws(' ',nombres_paci,apellidos_paci)as paciente FROM pacientes where estado='NO'$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_COMBO_ROL` ()  SELECT id_tipo_usuario,nombre_tipo_usu FROM `tipo_usuario`$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_COMBO_TRATAMIENTO` ()  SELECT servicio_id,nombre_servi FROM servicios
WHERE estatus_servi='ACTIVO'$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_CONFECHAS` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
sum(gasto_monto) as total,
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	gasto.id_gasto, 
	gasto.tipo_gasto,
	gasto.gasto,
	gasto.gasto_cantidad, 
	gasto.gasto_monto,
	CONCAT_WS(' ','S/.',gasto_monto) AS monto, 
	gasto.gasto_fecharegis,
	DATE_FORMAT(gasto_fecharegis, "%d-%m-%Y")as fecha
FROM
	gasto
	ORDER BY gasto_fecharegis desc;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_CONSULTA` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	consulta.consulta_id, 
	consulta.consulta_descripcion, 
	consulta.consulta_fecharegisro,
	DATE_FORMAT(consulta_fecharegisro, "%d-%m-%Y")as fecha,
	consulta.consulta_diagnostico_presuntivo, 
	consulta.consulta_diagnostico_definitivo, 
	consulta.consulta_estatus, 
	citas.cita_nroatencion, 
	citas.fecha_cita, 
	citas.medico_id, 
	citas.id_paciente, 
	citas.cita_descripcion, 
	pacientes.dni_paci, 
	CONCAT_WS(' ',nombres_paci,apellidos_paci)AS paciente
FROM
	citas
	INNER JOIN
	consulta
	ON 
		citas.cita_id = consulta.cita_id
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
		ORDER BY consulta_fecharegisro desc;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_CONSULTA_BUSQUEDA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	consulta.consulta_id, 
	consulta.consulta_descripcion, 
	consulta.consulta_fecharegisro,
	DATE_FORMAT(consulta_fecharegisro, "%d-%m-%Y")as fecha,
	consulta.consulta_diagnostico_presuntivo, 
	consulta.consulta_diagnostico_definitivo, 
	consulta.consulta_estatus, 
	citas.cita_nroatencion, 
	citas.fecha_cita, 
	citas.medico_id, 
	citas.id_paciente, 
	citas.cita_descripcion, 
	pacientes.dni_paci, 
	CONCAT_WS(' ',nombres_paci,apellidos_paci)AS paciente
FROM
	citas
	INNER JOIN
	consulta
	ON 
		citas.cita_id = consulta.cita_id
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
		
	WHERE consulta.consulta_fecharegisro BETWEEN FECHAINICIO AND FECHAFIN
	ORDER BY consulta_fecharegisro desc;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_CONSULTA_HISTO` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	historia.historia_id,
	historia.nro_historia,
	consulta.consulta_id, 
	consulta.consulta_descripcion, 
	consulta.consulta_fecharegisro,
    DATE_FORMAT(consulta_fecharegisro, "%d-%m-%Y")as fecha,
	consulta.consulta_diagnostico_presuntivo, 
	consulta.consulta_diagnostico_definitivo,
	dni_paci,
	CONCAT_WS(' ',pacientes.nombres_paci,pacientes.apellidos_paci) AS paciente
	
FROM
	consulta
	INNER JOIN
	citas
	ON 
		consulta.cita_id = citas.cita_id
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
	INNER JOIN
	historia
	ON 
		pacientes.paciente_id = historia.id_paciente
		where consulta_fecharegisro=CURDATE();
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_DETALLE_TRATAMIENTO` (IN `IDFUA` INT)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
		CONCAT_WS(' ','S/.',fua.totaltratamiento) as total, 
	tratamiento.nombre_trata, 
	detalle_tratamiento.Fecha,
	    DATE_FORMAT(detalle_tratamiento.Fecha, "%d-%m-%Y")as fecha,
	CONCAT_WS(' ','S/.',tratamiento.tarifa_trata) as precio,
	detalle_tratamiento.Hora, 
	detalle_tratamiento.cantidad, 
	CONCAT_WS(' ','S/.',detalle_tratamiento.SubTotal) as subtotal, 
	fua.id_fua
FROM
	detalle_tratamiento
	INNER JOIN
	tratamiento
	ON 
		detalle_tratamiento.id_tratamiento = tratamiento.tratamiento_id
	INNER JOIN
	fua
	ON 
		detalle_tratamiento.fua_id = fua.id_fua
		
		WHERE detalle_tratamiento.fua_id=IDFUA;
		
		end$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_DIFERENCIA1` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
declare fecha_inicio date;
declare fecha_fin date;
declare totalgasto decimal(10,2);
declare totalingresos decimal(10,2);
declare total decimal(10,2);
SET @fecha_inicio:=FECHAINICIO;
SET @fecha_fin := FECHAFIN;
SET @totalgasto:=(SELECT  SUM(gasto_monto) from gasto WHERE gasto.gasto_fecharegis BETWEEN FECHAINICIO and FECHAFIN);
SET @totalingresos:=(SELECT SUM(monto_pago) from pagos WHERE pagos.fechar_regis BETWEEN FECHAINICIO and FECHAFIN);
set @total:=@totalingresos-@totalgasto;
SELECT distinct @fecha_inicio:= DATE_FORMAT(@fecha_inicio, "%d-%m-%Y")as FechaInicial,
@fecha_fin:= DATE_FORMAT(@fecha_fin, "%d-%m-%Y")as FechaFinal, 

CONCAT_WS(' ','S/.',@totalingresos)as totalingresos,
CONCAT_WS(' ','S/.',@totalgasto)as totalgasto,
CONCAT_WS(' ','S/.',@total) AS Diferencia
FROM
pagos
WHERE pagos.fechar_regis BETWEEN FECHAINICIO and FECHAFIN is not null;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_DOCTOR` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	medico.medico_id, 
	medico.medico_dni,
	medico.COP,
	medico.medico_nombre, 
	CONCAT_WS(' ',medico.medico_nombre,medico.medico_apellidos) AS medico, 
	medico.medico_apellidos, 
	medico.medico_direccion, 
	medico.medico_celular, 
	medico.medico_sexo, 
	medico.id_usuario, 
	usuario.usuario_usu, 
	usuario.correo_usu, 
	usuario.id_tipo_usu,
	tipo_usuario.nombre_tipo_usu
FROM
	medico
	INNER JOIN
	usuario
	ON 
		medico.id_usuario = usuario.usuario_id
	INNER JOIN
	tipo_usuario
	ON 
		usuario.id_tipo_usu = tipo_usuario.id_tipo_usuario;
		END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_ESPECIALIDAD` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	servicios.servicio_id, 
	servicios.nombre_servi, 
	servicios.descripcion_servi, 
	servicios.estatus_servi
FROM
	servicios;
	
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_GASTOS` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	gasto.id_gasto, 
	gasto.tipo_gasto,
	gasto.gasto,
	gasto.gasto_cantidad, 
	gasto.gasto_monto,
	CONCAT_WS(' ','S/.',gasto_monto) AS monto, 
	gasto.gasto_fecharegis,
	DATE_FORMAT(gasto_fecharegis, "%d-%m-%Y")as fecha
FROM
	gasto
	ORDER BY gasto_fecharegis desc;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_GASTOS_BUSQUEDA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
gasto.id_gasto, 
gasto.tipo_gasto,
gasto.gasto,
gasto.gasto_cantidad, 
gasto.gasto_monto,
CONCAT_WS(' ','S/.',gasto_monto) AS monto, 
gasto.gasto_fecharegis,
DATE_FORMAT(gasto_fecharegis, "%d-%m-%Y")as fecha
FROM
gasto
WHERE gasto.gasto_fecharegis BETWEEN FECHAINICIO AND FECHAFIN
ORDER BY gasto_fecharegis desc;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_HC` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
historia_id,
nro_historia,
dni_paci,
nombres_paci,
apellidos_paci,
CONCAT_WS(' ',nombres_paci,apellidos_paci)as paciente,
fecha_nacimiento,
lugar_nacimiento,
lugar_procedencia,
sexo_paci,
DATE_FORMAT(fecha_nacimiento, "%d-%m-%Y")as fechanacimiento,
TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())as edades,
direccion_paci,
celular_paci,
ocupacion,
estado_civil,
Raza,
grado_instruccion,
religion,
nombre_ape_acompañante,
enfermedad_actual,
sig_sintomas_principales,
funciones_biologicas,
antecedentes,
antecedentes_familiares,
tipo_de_enfermedad,
relato_cronologico,
antecedentes_personales,
presion_arterial,
frecuencia_cardiaca,
frecuencia_respiratoria,
pulso,
temperatura,
descripcion_examen,
historia_fecharegistro,
hilo_dental,
dolor_pieza_dental,
mal_olor_sabor,
DATE_FORMAT(historia_fecharegistro, "%d-%m-%Y")as fecha,
id_paciente,
DATE_FORMAT(historia_fechamodificacion, "%d-%m-%Y")as fechamodificado 
FROM pacientes p inner join historia h
on p.paciente_id=h.id_paciente
ORDER BY nro_historia DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_HC_POR_FECHAS1` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
historia_id,
nro_historia,
dni_paci,
nombres_paci,
apellidos_paci,
CONCAT_WS(' ',nombres_paci,apellidos_paci)as paciente,
fecha_nacimiento,
lugar_nacimiento,
lugar_procedencia,
sexo_paci,
DATE_FORMAT(fecha_nacimiento, "%d-%m-%Y")as fechanacimiento,
TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())as edades,
direccion_paci,
celular_paci,
ocupacion,
estado_civil,
Raza,
grado_instruccion,
religion,
nombre_ape_acompañante,
enfermedad_actual,
sig_sintomas_principales,
funciones_biologicas,
antecedentes,
antecedentes_familiares,
tipo_de_enfermedad,
relato_cronologico,
antecedentes_personales,
presion_arterial,
frecuencia_cardiaca,
frecuencia_respiratoria,
pulso,
temperatura,
descripcion_examen,
historia_fecharegistro,
hilo_dental,
dolor_pieza_dental,
mal_olor_sabor,
DATE_FORMAT(historia_fecharegistro, "%d-%m-%Y")as fecha,
id_paciente,
DATE_FORMAT(historia_fechamodificacion, "%d-%m-%Y")as fechamodificado 

FROM pacientes p inner join historia h
on p.paciente_id=h.id_paciente
WHERE historia_fecharegistro BETWEEN FECHAINICIO AND FECHAFIN
ORDER BY nro_historia desc;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_HISTORIAL` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	fua.id_fua, 
	fua.fecharegis_fua,
    DATE_FORMAT(fecharegis_fua, "%d-%m-%Y")as fecha,
	fua.id_consulta, 
	fua.id_historia,
	consulta.consulta_id,
	consulta.consulta_descripcion, 
	consulta.consulta_diagnostico_presuntivo, 
	consulta.consulta_diagnostico_definitivo, 
	pacientes.dni_paci,
	CONCAT_WS(' ',pacientes.nombres_paci,pacientes.apellidos_paci) as paciente,
	medico_dni,	
	CONCAT_WS(' ',medico.medico_nombre,medico.medico_apellidos)as medico,
	CONCAT(' ','S/.',totaltratamiento) as total
FROM
	fua
	INNER JOIN
	consulta
	ON 
		fua.id_consulta = consulta.consulta_id
	INNER JOIN
	citas
	ON 
		consulta.cita_id = citas.cita_id
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
	INNER JOIN
	medico
	ON 
		citas.medico_id = medico.medico_id
		ORDER BY fecharegis_fua DESC;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_HISTORIAL_FECHAS` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	fua.id_fua, 
	fua.fecharegis_fua,
    DATE_FORMAT(fecharegis_fua, "%d-%m-%Y")as fecha,
	fua.id_consulta, 
	fua.id_historia,
		consulta.consulta_id,

	consulta.consulta_diagnostico_presuntivo, 
	consulta.consulta_diagnostico_definitivo,
		consulta.consulta_descripcion, 

	pacientes.dni_paci,
	CONCAT_WS(' ',pacientes.nombres_paci,pacientes.apellidos_paci) as paciente,
medico_dni,
CONCAT_WS(' ',medico.medico_nombre,medico.medico_apellidos)as medico,
	CONCAT(' ','S/.',totaltratamiento) as total

FROM
	fua
	INNER JOIN
	consulta
	ON 
		fua.id_consulta = consulta.consulta_id
	INNER JOIN
	citas
	ON 
		consulta.cita_id = citas.cita_id
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
	INNER JOIN
	medico
	ON 
		citas.medico_id = medico.medico_id
	WHERE 	fua.fecharegis_fua BETWEEN FECHAINICIO AND FECHAFIN
			ORDER BY fecharegis_fua DESC;

	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_INGRESOS` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	CONCAT_WS(' ',pacientes.nombres_paci,pacientes.apellidos_paci) as paciente, 
	DATE_FORMAT(pagos.fechar_regis, "%d-%m-%Y")as fecha,
	CONCAT_WS(' ','S/.',pagos.monto_pago) AS monto,
	id_pago
FROM
	pacientes
	INNER JOIN
	precio_pactado
	ON 
		pacientes.paciente_id = precio_pactado.id_paciente
	INNER JOIN
	pagos
	ON 
		precio_pactado.id_precio_pactado = pagos.precio_pactado_id
		ORDER BY fechar_regis DESC;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_INGRESOS_POR_FECHA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	CONCAT_WS(' ',pacientes.nombres_paci,pacientes.apellidos_paci) as paciente, 
	DATE_FORMAT(pagos.fechar_regis, "%d-%m-%Y")as fecha,
	CONCAT_WS(' ','S/.',pagos.monto_pago) AS monto,
	fechar_regis,
	id_pago
FROM
	pacientes
	INNER JOIN
	precio_pactado
	ON 
		pacientes.paciente_id = precio_pactado.id_paciente
	INNER JOIN
	pagos
	ON 
		precio_pactado.id_precio_pactado = pagos.precio_pactado_id
		WHERE pagos.fechar_regis BETWEEN FECHAINICIO AND FECHAFIN
ORDER BY fecha_registro DESC;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_PACIENTE` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
paciente_id,
dni_paci,
nombres_paci,
apellidos_paci,
CONCAT_WS(' ',nombres_paci,apellidos_paci)as Paciente,
sexo_paci,
fecha_nacimiento,
lugar_nacimiento,
edad,
celular_paci,
direccion_paci,
estado
FROM pacientes
ORDER BY paciente_id DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_PACIENTE_CITA` ()  SELECT
	citas.cita_id, 
	citas.cita_nroatencion, 
	CONCAT_WS(' ',nombres_paci,apellidos_paci)as paciente
FROM
	citas
	INNER JOIN
	pacientes
	ON 
		citas.id_paciente = pacientes.paciente_id
		where fecha_cita=CURDATE() and cita_estado='PENDIENTE'$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_PACIENTE_COMBO` ()  SELECT paciente_id,CONCAT_WS(' ',nombres_paci,apellidos_paci)as paciente FROM `pacientes`$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_PAGOS` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	pacientes.dni_paci, 
	CONCAT_WS(' ',nombres_paci,apellidos_paci) as paciente,
	precio_pactado.id_precio_pactado,
	CONCAT_WS(' ','S/.',monto) AS montototal, 
	precio_pactado.monto, 
	CONCAT_WS(' ','S/.',saldo_pendiente) AS saldo, 
	precio_pactado.saldo_pendiente, 
	precio_pactado.fecha_registro,
	DATE_FORMAT(fecha_registro, "%d-%m-%Y")as fecha,
	precio_pactado.id_paciente, 
	precio_pactado.estado,
	precio_pactado.descripcion
FROM
	pacientes
	INNER JOIN
	precio_pactado
	ON 
		pacientes.paciente_id = precio_pactado.id_paciente
ORDER BY fecha_registro DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_PAGOS_POR_FECHA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	pacientes.dni_paci, 
	CONCAT_WS(' ',nombres_paci,apellidos_paci) as paciente,
	precio_pactado.id_precio_pactado,
	CONCAT_WS(' ','S/.',monto) AS montototal, 
	precio_pactado.monto, 
	CONCAT_WS(' ','S/.',saldo_pendiente) AS saldo, 
	precio_pactado.saldo_pendiente, 
	precio_pactado.fecha_registro,
	DATE_FORMAT(fecha_registro, "%d-%m-%Y")as fecha,
	precio_pactado.id_paciente, 
	precio_pactado.estado,
	precio_pactado.descripcion
FROM
	pacientes
	INNER JOIN
	precio_pactado
	ON 
		pacientes.paciente_id = precio_pactado.id_paciente
		WHERE precio_pactado.fecha_registro BETWEEN FECHAINICIO AND FECHAFIN
ORDER BY fecha_registro DESC;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TOTAL` ()  BEGIN
SELECT
id_gasto,
CONCAT_WS(' ','S/.',SUM(gasto_monto)) AS total 
FROM
	gasto
	ORDER BY gasto_fecharegis desc;
	END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TOTAL_INGRESOS` ()  SELECT CONCAT_WS(' ','S/.',SUM(monto_pago)) AS total FROM pagos$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TOTAL_INGRESOS_POR_FECHITAS` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
declare fecha_inicio date;
declare fecha_fin date;
SET @fecha_inicio:=FECHAINICIO;
SET @fecha_fin := FECHAFIN;
SELECT
@fecha_inicio:= DATE_FORMAT(@fecha_inicio, "%d-%m-%Y")as FechaInicial,
@fecha_fin:= DATE_FORMAT(@fecha_fin, "%d-%m-%Y")as FechaFinal,
CONCAT_WS(' ','S/.',SUM(monto_pago)) AS total 
FROM
	pagos
WHERE pagos.fechar_regis BETWEEN FECHAINICIO and FECHAFIN;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TOTAL_PORFECHA` (IN `FECHAINICIO` DATE, IN `FECHAFIN` DATE)  BEGIN
declare fecha_inicio date;
declare fecha_fin date;
SET @fecha_inicio:=FECHAINICIO;
SET @fecha_fin := FECHAFIN;
SELECT
@fecha_inicio:= DATE_FORMAT(@fecha_inicio, "%d-%m-%Y")as FechaInicial,
@fecha_fin:= DATE_FORMAT(@fecha_fin, "%d-%m-%Y")as FechaFinal,
CONCAT_WS(' ','S/.',SUM(gasto_monto)) AS total 
FROM
	gasto
WHERE gasto_fecharegis BETWEEN FECHAINICIO and FECHAFIN;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TRATAMIENTO` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
tratamiento_id,
nombre_trata,
descripcion_trata,
nombre_servi,
tarifa_trata,
CONCAT_WS(' ','S/.',tarifa_trata) AS tarifa, 
estado_trata,
especialidad_id,
servicio_id
FROM tratamiento inner join servicios on especialidad_id =servicio_id
order by Posicion;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_TRATAMIENTO_COMBO` ()  SELECT
tratamiento_id,
nombre_trata
FROM tratamiento
WHERE estado_trata='ACTIVO'$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_USUARIO` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
usuario_id,
usuario_usu,
correo_usu,
sexo_usu,
id_tipo_usu, 
usu_status,
nombre_tipo_usu
FROM usuario inner join tipo_usuario on id_tipo_usu=id_tipo_usuario;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LISTAR_VER_CONTROLES` (IN `IDFUA` INT)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,
	controles.Nro_control, 
	controles.`Descripcion`, 
	    DATE_FORMAT(controles.Fecha_Control, "%d-%m-%Y %k:%i:%s")as fecha, 
	fua.id_fua, 
	controles.fua_id
FROM
	fua
	INNER JOIN
	controles
	ON 
		fua.id_fua = controles.fua_id
		
		WHERE controles.fua_id=IDFUA;
		
		end$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_LITAR_GRAFI` ()  SELECT tipo_gasto, SUM(gasto_monto)as TOTAL_INSTRUMENTO FROM gasto WHERE tipo_gasto='INSTRUMENTO'
UNION
SELECT tipo_gasto, SUM(gasto_monto)as TOTAL_material  FROM gasto WHERE tipo_gasto='MATERIAL'
UNION
SELECT tipo_gasto, SUM(gasto_monto)as TOTAL_alquiler FROM gasto WHERE tipo_gasto='ALQUILER'$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_CITA` (IN `IDCITA` INT, IN `IDPACIENTE` INT, IN `FECHAACTUAL` DATE, IN `FECHANUEVA` DATE, IN `HORAACTUAL` TIME, IN `HORANUEVA` TIME, IN `ESTADO` VARCHAR(20), IN `DESCRIPCION` TEXT)  BEGIN
DECLARE CANTIDAD INT;
IF FECHAACTUAL =FECHANUEVA and HORAACTUAL=HORANUEVA THEN
UPDATE citas
SET
id_paciente=IDPACIENTE,
fecha_cita=FECHANUEVA,
hora_cita=HORANUEVA,
cita_estado=ESTADO,
cita_descripcion=DESCRIPCION
WHERE cita_id=IDCITA;
SELECT 1;
else
SET @CANTIDAD:=(SELECT count(*) from citas where fecha_cita=FECHANUEVA AND hora_cita = HORANUEVA);
IF  @CANTIDAD=0 THEN
UPDATE citas
SET
id_paciente=IDPACIENTE,
fecha_cita=FECHANUEVA,
hora_cita=HORANUEVA,
cita_estado=ESTADO,
cita_descripcion=DESCRIPCION
WHERE cita_id=IDCITA;
SELECT 1; 
ELSE
SELECT 2;
	
	END IF;
	END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_CONTRA_USUARIO` (IN `IDUSUARIO` INT, IN `CONTRANUEVA` VARCHAR(250))  UPDATE usuario SET
contrasena_usu=CONTRANUEVA
where usuario_id=IDUSUARIO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_DOCTOR` (IN `IDDOCTOR` INT, IN `DNIACTUAL` CHAR(9), IN `DNINUEVO` CHAR(9), IN `NOMBRE` VARCHAR(50), `APELLIDOS` VARCHAR(50), IN `DIRECCION` TEXT, IN `CELULAR` CHAR(9), IN `SEXO` VARCHAR(10))  BEGIN
DECLARE CANTIDAD INT;
IF DNIACTUAL=DNINUEVO THEN
UPDATE medico SET 
medico_dni=DNIACTUAL,
medico_nombre=NOMBRE,
medico_apellidos=APELLIDOS,
medico_direccion=DIRECCION,
medico_celular=CELULAR,
medico_sexo=SEXO
WHERE 
medico_id=IDDOCTOR;
select 1;
ELSE
SET @CANTIDAD:=(SELECT COUNT(*) FROM medico WHERE  medico_dni=DNINUEVO);
IF @CANTIDAD =0 THEN
UPDATE medico SET 
medico_dni=DNINUEVO,
medico_nombre=NOMBRE,
medico_apellidos=APELLIDOS,
medico_direccion=DIRECCION,
medico_celular=CELULAR,
medico_sexo=SEXO
WHERE 
medico_id=IDDOCTOR;
select 1;
ELSE 
SELECT 2;
END IF;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_ESPECIALIDAD` (IN `IDESPECIALIDAD` INT, IN `NOMBRE` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255))  UPDATE servicios 
SET 
nombre_servi=NOMBRE,
descripcion_servi=DESCRIPCION
WHERE servicio_id=IDESPECIALIDAD$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_ESTATUS_CITA` (IN `IDCITA` INT, IN `ESTADO` VARCHAR(255))  UPDATE citas SET cita_estado=ESTADO 
WHERE cita_id  =IDCITA$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_ESTATUS_ESPECIALIDAD` (IN `IDESPECIALIDAD` INT, IN `ESTADO` VARCHAR(10))  UPDATE servicios SET estatus_servi=ESTADO 
WHERE servicio_id  =IDESPECIALIDAD$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_ESTATUS_TRATAMIENTO` (IN `ID_TRATAMIENTO` INT, IN `ESTATUS` VARCHAR(20))  UPDATE tratamiento SET estado_trata=ESTATUS
WHERE tratamiento_id=ID_TRATAMIENTO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_ESTATUS_USUARIO` (IN `ID_USUARIO` INT, IN `ESTATUS` VARCHAR(20))  UPDATE usuario SET usu_status=ESTATUS
WHERE usuario_id =ID_USUARIO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_PACIENTE` (IN `IDPACIENTE` INT, IN `DNIACTUAL` VARCHAR(8), IN `DNI` VARCHAR(8), IN `NOMBRES` VARCHAR(50), IN `APELLIDOS` VARCHAR(50), IN `SEXO` VARCHAR(10), IN `FECHANACIMIENTO` DATE, IN `LUGAR_NACIMIENTO` VARCHAR(255), IN `CELULAR` VARCHAR(9), IN `DIRECCION` VARCHAR(255))  BEGIN
DECLARE CANTIDAD INT;
DECLARE EDAD INT;
SET @EDAD:=(SELECT TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())FROM pacientes WHERE paciente_id= (SELECT MAX(IDPACIENTE) FROM  pacientes));
IF DNIACTUAL =DNI THEN
UPDATE pacientes
SET
dni_paci=DNI,
nombres_paci=NOMBRES,
apellidos_paci=APELLIDOS,
sexo_paci=SEXO,
fecha_nacimiento=FECHANACIMIENTO,
lugar_nacimiento=LUGAR_NACIMIENTO,
edad=@EDAD,
celular_paci=CELULAR,
direccion_paci=DIRECCION
WHERE paciente_id =IDPACIENTE;
SELECT 1;
ELSE

	SET @CANTIDAD:=(SELECT count(*) from pacientes where dni_paci =DNI);
IF @CANTIDAD=0 THEN
	UPDATE pacientes
	SET
	dni_paci=DNI,
	nombres_paci=NOMBRES,
	apellidos_paci=APELLIDOS,
	sexo_paci=SEXO,
	fecha_nacimiento=FECHANACIMIENTO,
	lugar_nacimiento=LUGAR_NACIMIENTO,
	edad=@EDAD,
	celular_paci=CELULAR,
	direccion_paci=DIRECCION
	WHERE paciente_id =IDPACIENTE;
	SELECT 1; 
ELSE
	 SELECT 2;
	END IF;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_TRATAMIENTO` (IN `IDTRATAMIENTO` INT, IN `NOMBRE` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255), IN `ESPECIALIDAD` VARCHAR(50), IN `TARIFA` DECIMAL(10,2))  UPDATE tratamiento
SET
nombre_trata=NOMBRE,
descripcion_trata=DESCRIPCION,
especialidad_id=ESPECIALIDAD,
tarifa_trata=TARIFA
WHERE tratamiento_id=IDTRATAMIENTO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_MODIFICAR_USUARIO` (IN `IDUSUARIO` INT, IN `USUARIOACTUAL` VARCHAR(30), IN `USUARIONUEVO` VARCHAR(30), IN `CORREOACTUAL` VARCHAR(30), IN `CORREONUEVO` VARCHAR(30), IN `SEXO` VARCHAR(10), IN `ROL` INT)  BEGIN
DECLARE CANTIDAD INT;
IF USUARIOACTUAL=USUARIONUEVO AND CORREOACTUAL=CORREONUEVO THEN
UPDATE usuario 
SET 
usuario_usu=USUARIONUEVO,
correo_usu=CORREONUEVO,
sexo_usu=SEXO,
id_tipo_usu=ROL
WHERE usuario_id=IDUSUARIO;
select 1;
ELSE
SET @CANTIDAD:=(SELECT COUNT(*) FROM usuario WHERE usuario_usu=USUARIONUEVO or correo_usu=CORREONUEVO);
IF @CANTIDAD = 0 THEN
UPDATE usuario 
SET 
usuario_usu=USUARIONUEVO,
correo_usu=CORREONUEVO,
sexo_usu=SEXO,
id_tipo_usu=ROL
WHERE usuario_id=IDUSUARIO;
select 1;
ELSE 
SELECT 2;
END IF;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_CITA` (IN `IDPACIENTE` INT, IN `FECHA` DATE, IN `HORA` TIME, IN `IDDOCTOR` INT, IN `DESCRIPCION` TEXT)  BEGIN
DECLARE NUMCITA INT;
DECLARE CANTIDAD INT;
SET @NUMCITA:=(SELECT COUNT(*)+1 FROM citas WHERE fecha_cita=FECHA);
SET @CANTIDAD:=(SELECT count(*) from citas where fecha_cita=FECHA and hora_cita = HORA);
IF  @CANTIDAD=0 THEN
INSERT INTO citas(cita_nroatencion,fecha_cita,hora_cita,medico_id,id_paciente,cita_estado,cita_descripcion)
VALUES(@NUMCITA,FECHA,HORA,IDDOCTOR,IDPACIENTE,'PENDIENTE',DESCRIPCION);
SELECT LAST_INSERT_ID();
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_CONSULTA` (IN `ID` INT, IN `DESCRIPCION` VARCHAR(255), IN `DIAGNOSTICO1` VARCHAR(255), IN `DIAGNOSTICO2` VARCHAR(255))  BEGIN 
INSERT INTO consulta(consulta_descripcion,consulta_fecharegisro,consulta_diagnostico_presuntivo,consulta_diagnostico_definitivo,consulta_estatus,cita_id) values(DESCRIPCION,CURDATE(),DIAGNOSTICO1,DIAGNOSTICO2,'ATENDIDO',ID);
update citas set cita_estado='ATENDIDO' WHERE cita_id=ID;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_DETALLE_TRATAMIENTO` (IN `ID` INT, IN `TRATAMIENTO` INT, IN `FECHA` DATE, IN `HORA` TIME, IN `CANTIDAD` INT, IN `SUBTOTAL` DECIMAL(10,2))  INSERT INTO detalle_tratamiento(Fecha,Hora,cantidad,SubTotal,fua_id,id_tratamiento)values
(FECHA,HORA,CANTIDAD,SUBTOTAL,ID,TRATAMIENTO)$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_DOCTOR` (IN `DNI` CHAR(9), IN `NOMBRE` VARCHAR(50), `APELLIDOS` VARCHAR(50), IN `DIRECCION` TEXT, IN `CELULAR` CHAR(9), IN `SEXO` VARCHAR(10), IN `USUARIO` VARCHAR(30), IN `CONTRASEÑA` VARCHAR(100), IN `ROL` INT, IN `EMAIL` VARCHAR(30))  BEGIN
DECLARE CANTIDAD INT;
DECLARE CANTIDADME INT;
SET @CANTIDAD:=(SELECT COUNT(*) FROM usuario WHERE  usuario_usu=USUARIO or correo_usu=EMAIL);
IF @CANTIDAD=0 THEN
SET @CANTIDADME:=(SELECT COUNT(*) FROM medico WHERE  medico_dni=DNI);
IF @CANTIDADME =0 THEN
	INSERT INTO usuario(usuario_usu,contrasena_usu,correo_usu,sexo_usu,id_tipo_usu,usu_status,usu_intento)		VALUES(USUARIO,CONTRASEÑA,EMAIL,SEXO,ROL,'ACTIVO',0);
	
	
	INSERT INTO medico(medico_dni,medico_nombre,medico_apellidos,medico_direccion,medico_celular,medico_sexo,id_usuario)
	VALUES(DNI,NOMBRE,APELLIDOS,DIRECCION,CELULAR,SEXO,(SELECT MAX(usuario_id) from usuario));
	select 1;
ELSE
SELECT 2;
END IF;
ELSE
SELECT 2;

END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_ESPECIALIDAD` (IN `NOMBRE` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255))  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*) from servicios where nombre_servi= NOMBRE);
IF @CANTIDAD=0 THEN
INSERT INTO servicios(nombre_servi,descripcion_servi,estatus_servi) VALUES(NOMBRE,DESCRIPCION,'ACTIVO');
SELECT 1;
ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_GASTO` (IN `TIPO` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255), IN `CANTIDAD` INT, IN `MONTO` DECIMAL(10,2))  INSERT INTO gasto(tipo_gasto,gasto,gasto_cantidad,gasto_monto,gasto_fecharegis)VALUES
(TIPO,DESCRIPCION,CANTIDAD,MONTO,CURDATE())$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_HC` (IN `IDPACIENTE` INT, IN `OCUPACION` VARCHAR(255), IN `ESTADOCIVIL` VARCHAR(10), IN `RAZA` VARCHAR(25), IN `GRADO_INSTRUCCION` VARCHAR(25), IN `RELIGION` VARCHAR(25), IN `LUGARPROCEDENCIA` VARCHAR(255), IN `NOMBREACOMPAÑANTE` VARCHAR(255), IN `ENFERMEDADACTUAL` VARCHAR(255), IN `SINTOMASPRINCIPALES` VARCHAR(255), IN `FUNCIONESBIOLOGICAS` VARCHAR(255), IN `ANTECEDENTES` VARCHAR(255), `ANTECEDENTESFAMILIARES` VARCHAR(255), IN `TIPOENFERMEDAD` VARCHAR(255), IN `RELATOCRONOLOGICO` VARCHAR(255), IN `ANTECEDENTESPERSONALES` VARCHAR(255), IN `PRESIONARTERIAL` VARCHAR(10), IN `FRECUENCIACARDIACA` VARCHAR(10), IN `FRECUENCIARESPIRATORIA` VARCHAR(10), IN `PULSO` VARCHAR(10), IN `TEMPERATURA` VARCHAR(10), IN `DESCRIPCIONEXAMEN` TEXT)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*) from historia where nro_historia=nro_historia);
IF  @CANTIDAD=0 THEN
INSERT INTO historia(ocupacion,estado_civil,Raza,grado_instruccion,religion,lugar_procedencia,nombre_ape_acompañante,enfermedad_actual,sig_sintomas_principales,funciones_biologicas,antecedentes,antecedentes_familiares,tipo_de_enfermedad,relato_cronologico,antecedentes_personales,presion_arterial,frecuencia_cardiaca,frecuencia_respiratoria,pulso,temperatura,descripcion_examen,id_paciente,historia_fecharegistro) VALUES(OCUPACION,ESTADOCIVIL,RAZA,GRADO_INSTRUCCION,RELIGION,LUGARPROCEDENCIA,NOMBREACOMPAÑANTE,ENFERMEDADACTUAL,SINTOMASPRINCIPALES,FUNCIONESBIOLOGICAS,ANTECEDENTES,ANTECEDENTESFAMILIARES,TIPOENFERMEDAD,RELATOCRONOLOGICO,ANTECEDENTESPERSONALES,PRESIONARTERIAL,FRECUENCIACARDIACA,FRECUENCIARESPIRATORIA,PULSO,TEMPERATURA,DESCRIPCIONEXAMEN,IDPACIENTE,CURDATE());
SELECT 1;
SELECT LAST_INSERT_ID();

ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_HC1` (IN `IDPACIENTE` INT, IN `OCUPACION` VARCHAR(255), IN `ESTADOCIVIL` VARCHAR(10), IN `RAZA` VARCHAR(25), IN `GRADO_INSTRUCCION` VARCHAR(25), IN `RELIGION` VARCHAR(25), IN `LUGARPROCEDENCIA` VARCHAR(255), IN `NOMBREACOMPAÑANTE` VARCHAR(255), IN `ENFERMEDADACTUAL` VARCHAR(255), IN `SINTOMASPRINCIPALES` VARCHAR(255), IN `FUNCIONESBIOLOGICAS` VARCHAR(255), IN `ANTECEDENTES` VARCHAR(255), `ANTECEDENTESFAMILIARES` VARCHAR(255), IN `TIPOENFERMEDAD` VARCHAR(255), IN `RELATOCRONOLOGICO` VARCHAR(255), IN `ANTECEDENTESPERSONALES` VARCHAR(255), IN `PRESIONARTERIAL` VARCHAR(10), IN `FRECUENCIACARDIACA` VARCHAR(10), IN `FRECUENCIARESPIRATORIA` VARCHAR(10), IN `PULSO` VARCHAR(10), IN `TEMPERATURA` VARCHAR(10), IN `DESCRIPCIONEXAMEN` TEXT, IN `HILODENTAL` CHAR(2), IN `PIEZADENTAL` CHAR(2), IN `MALOLORSABOR` CHAR(2))  begin 
INSERT INTO historia(ocupacion,estado_civil,Raza,grado_instruccion,religion,lugar_procedencia,nombre_ape_acompañante,enfermedad_actual,sig_sintomas_principales,funciones_biologicas,antecedentes,antecedentes_familiares,tipo_de_enfermedad,relato_cronologico,antecedentes_personales,presion_arterial,frecuencia_cardiaca,frecuencia_respiratoria,pulso,temperatura,descripcion_examen,hilo_dental,dolor_pieza_dental,mal_olor_sabor,id_paciente,historia_fecharegistro) VALUES(OCUPACION,ESTADOCIVIL,RAZA,GRADO_INSTRUCCION,RELIGION,LUGARPROCEDENCIA,NOMBREACOMPAÑANTE,ENFERMEDADACTUAL,SINTOMASPRINCIPALES,FUNCIONESBIOLOGICAS,ANTECEDENTES,ANTECEDENTESFAMILIARES,TIPOENFERMEDAD,RELATOCRONOLOGICO,ANTECEDENTESPERSONALES,PRESIONARTERIAL,FRECUENCIACARDIACA,FRECUENCIARESPIRATORIA,PULSO,TEMPERATURA,DESCRIPCIONEXAMEN,HILODENTAL,PIEZADENTAL,MALOLORSABOR,IDPACIENTE,CURDATE());
UPDATE pacientes SET estado='SI' WHERE paciente_id=IDPACIENTE;
end$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_HISTORIAL` (IN `IDCONSULTA` INT, IN `IDHISTORIA` INT, IN `TOTALTRATAMIENTO` DECIMAL(10,2), IN `OBSERVACION` TEXT)  BEGIN 
INSERT INTO fua(fecharegis_fua,id_consulta,id_historia,totaltratamiento,Observaciones)VALUES
(CURDATE(),IDCONSULTA,IDHISTORIA,TOTALTRATAMIENTO,OBSERVACION);
SELECT LAST_INSERT_ID();
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_PACIENTE` (IN `DNI` VARCHAR(8), IN `NOMBRES` VARCHAR(50), IN `APELLIDOS` VARCHAR(50), IN `SEXO` VARCHAR(10), IN `FECHANACIMIENTO` DATE, IN `LUGAR_NACIMIENTO` VARCHAR(255), IN `CELULAR` VARCHAR(9), IN `DIRECCION` VARCHAR(255))  BEGIN
DECLARE CANTIDAD INT;
DECLARE EDAD INT;
SET @EDAD:=(SELECT TIMESTAMPDIFF(YEAR,fecha_nacimiento,CURDATE())FROM pacientes WHERE paciente_id= (SELECT MAX(paciente_id) FROM  pacientes));
SET @CANTIDAD:=(SELECT count(*) from pacientes where dni_paci = DNI);
IF  @CANTIDAD=0 THEN
INSERT INTO pacientes(dni_paci,nombres_paci,apellidos_paci,sexo_paci,fecha_nacimiento,lugar_nacimiento,edad,celular_paci,direccion_paci,estado) VALUES(DNI,NOMBRES,APELLIDOS,SEXO,FECHANACIMIENTO,LUGAR_NACIMIENTO,@EDAD,
CELULAR,DIRECCION,'NO');
SELECT 1;
ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_PAGOS` (IN `IDPACIENTE` INT, IN `MONTO` DECIMAL(10,2), IN `DESCRIPCION` VARCHAR(500))  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*) from precio_pactado where fecha_registro=CURDATE() AND id_paciente=IDPACIENTE);
IF  @CANTIDAD=0 THEN
INSERT INTO precio_pactado(monto,saldo_pendiente,fecha_registro,id_paciente,estado,descripcion)
VALUES(MONTO,MONTO,CURDATE(),IDPACIENTE,'PENDIENTE',DESCRIPCION);
SELECT 1;
ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_TRATAMIENTO` (IN `NOMBRE` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255), IN `ESPECIALIDAD` VARCHAR(50), IN `TARIFA` DECIMAL(10,2))  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*) from tratamiento where nombre_trata = NOMBRE);
IF  @CANTIDAD=0 THEN
INSERT INTO tratamiento(nombre_trata,descripcion_trata,especialidad_id,tarifa_trata,estado_trata) VALUES(NOMBRE,DESCRIPCION,ESPECIALIDAD,TARIFA,'ACTIVO');
SELECT 1;
ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRAR_USUARIO` (IN `USUARIO` VARCHAR(30), IN `CONTRA` VARCHAR(100), IN `CORREO` VARCHAR(30), IN `SEXO` VARCHAR(10), IN `ROL` INT)  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*) from usuario where usuario_usu = USUARIO OR correo_usu=CORREO);
IF  @CANTIDAD=0 THEN
INSERT INTO usuario(usuario_usu,contrasena_usu,correo_usu,sexo_usu,id_tipo_usu,usu_status,usu_intento) VALUES(USUARIO,CONTRA,CORREO,SEXO,ROL,'ACTIVO',0);
SELECT 1;
ELSE
SELECT 2;
END IF;
END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REGISTRO_CONTROL` (IN `IDFUA` INT, IN `NROCONTROL` VARCHAR(255), IN `DESCRIPCION` VARCHAR(255))  INSERT INTO controles(Nro_control,Descripcion,Fecha_Control,fua_id) value(NROCONTROL,DESCRIPCION,CURRENT_TIMESTAMP(),IDFUA)$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REPORTE_HC` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT DISTINCT
@CANTIDAD:=@CANTIDAD+1 AS Posicion,  
	pacientes.*, 
	citas.*, 
	historia.*, 
	consulta.*, 
	fua.*, 
	tratamiento.*, 
	detalle_tratamiento.*, 
	tbl_odontograma_paciente.*, 
	tbl_odontograma_pacientefinal.*
FROM
	pacientes
	INNER JOIN
	citas
	ON 
		pacientes.paciente_id = citas.id_paciente
	INNER JOIN
	consulta
	ON 
		citas.cita_id = consulta.cita_id
	INNER JOIN
	historia
	ON 
		pacientes.paciente_id = historia.id_paciente
	INNER JOIN
	fua
	ON 
		consulta.consulta_id = fua.id_consulta AND
		historia.historia_id = fua.id_historia
	INNER JOIN
	detalle_tratamiento
	ON 
		fua.id_fua = detalle_tratamiento.fua_id
	INNER JOIN
	tratamiento
	ON 
		detalle_tratamiento.id_tratamiento = tratamiento.tratamiento_id,
	tbl_odontograma_paciente,
	tbl_odontograma_pacientefinal
WHERE
	dni_paci = "88881181" AND fecharegis_fua="2021-08-30";
	end$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_REPORTE_HC1` ()  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD=0;
SELECT DISTINCT
@CANTIDAD:=@CANTIDAD+1 AS Posicion, 
	pacientes.*, 
	citas.*, 
	consulta.*, 
	historia.*, 
	fua.*, 
	tbl_odontograma_paciente.*, 
	detalle_tratamiento.*, 
	tratamiento.*
FROM
	pacientes
	INNER JOIN
	citas
	ON 
		pacientes.paciente_id = citas.id_paciente
	INNER JOIN
	consulta
	ON 
		citas.cita_id = consulta.cita_id
	INNER JOIN
	historia
	ON 
		pacientes.paciente_id = historia.id_paciente
	INNER JOIN
	fua
	ON 
		consulta.consulta_id = fua.id_consulta AND
		historia.historia_id = fua.id_historia
	INNER JOIN
	tbl_odontograma_paciente
	ON 
		consulta.consulta_id = tbl_odontograma_paciente.id_consulta
	INNER JOIN
	detalle_tratamiento
	ON 
		fua.id_fua = detalle_tratamiento.fua_id
	INNER JOIN
	tratamiento
	ON 
		detalle_tratamiento.id_tratamiento = tratamiento.tratamiento_id
		
		WHERE dni_paci="48115151"
		
union
		SELECT DISTINCT
@CANTIDAD:=@CANTIDAD+1 AS Posicion, 
	pacientes.*, 
	citas.*, 
	consulta.*, 
	historia.*, 
	fua.*, 
	tbl_odontograma_pacientefinal.*, 
	detalle_tratamiento.*, 
	tratamiento.*
FROM
	pacientes
	INNER JOIN
	citas
	ON 
		pacientes.paciente_id = citas.id_paciente
	INNER JOIN
	consulta
	ON 
		citas.cita_id = consulta.cita_id
	INNER JOIN
	historia
	ON 
		pacientes.paciente_id = historia.id_paciente
	INNER JOIN
	fua
	ON 
		consulta.consulta_id = fua.id_consulta AND
		historia.historia_id = fua.id_historia
	INNER JOIN
	tbl_odontograma_pacientefinal
	ON 
		consulta.consulta_id = tbl_odontograma_pacientefinal.id_consulta
	INNER JOIN
	detalle_tratamiento
	ON 
		fua.id_fua = detalle_tratamiento.fua_id
	INNER JOIN
	tratamiento
	ON 
		detalle_tratamiento.id_tratamiento = tratamiento.tratamiento_id
		
		WHERE dni_paci="48115151";
		
		end$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_RESTABLECER_CONTRA` (IN `EMAIL` VARCHAR(30), IN `CONTRA` VARCHAR(100))  BEGIN
DECLARE CANTIDAD INT;
SET @CANTIDAD:=(SELECT count(*)from usuario where correo_usu=EMAIL);
IF @CANTIDAD>0 THEN
UPDATE usuario SET 
contrasena_usu = CONTRA,
usu_intento=0
WHERE correo_usu=EMAIL;
select 1;
ELSE
select 2;

END IF;

END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TIPO_GASTO` (IN `TIPOGASTO` VARCHAR(255))  SELECT
CONCAT_WS(' ','S/.',SUM(gasto_monto)) AS total,
tipo_gasto
FROM
gasto
WHERE tipo_gasto =TIPOGASTO$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TOTAL_CITAS` ()  select count(cita_id) as total from citas where fecha_cita=CURDATE() and cita_estado="PENDIENTE"$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TOTAL_GASTOS_DIA` ()  SELECT CONCAT_WS(' ','S/.',SUM(gasto_monto)) as total FROM gasto WHERE gasto_fecharegis=CURDATE()$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TOTAL_INGRESOS_DIA` ()  SELECT CONCAT_WS(' ','S/.',SUM(monto_pago)) as total FROM pagos WHERE fechar_regis=CURDATE()$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TOTAL_PACIENTE` ()  SELECT COUNT(*) FROM pacientes$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TRAER_DNI_PACIENTE_H` (IN `ID` INT)  SELECT 
	pacientes.nombres_paci, 
	pacientes.dni_paci
FROM
	pacientes
	
	WHERE pacientes.paciente_id=ID
	ORDER BY pacientes.nombres_paci$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_TRAER_PRECIO_TRATAMIENTO_H` (IN `ID` INT)  SELECT 
	tratamiento.nombre_trata, 
	tratamiento.tarifa_trata
FROM
	tratamiento
	
	WHERE tratamiento.tratamiento_id=ID
	ORDER BY nombre_trata$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `SP_VERIFICAR_USUARIO` (IN `USUARIO` VARCHAR(20))  SELECT
usuario.usuario_id,
usuario.usuario_usu,
usuario.contrasena_usu,
usuario.sexo_usu,
usuario.correo_usu,
tipo_usuario.nombre_tipo_usu,
usuario.usu_status,
usuario.usu_intento
FROM usuario inner join tipo_usuario on usuario.id_tipo_usu=tipo_usuario.id_tipo_usuario WHERE  usuario_usu=BINARY USUARIO$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auxiliar`
--

CREATE TABLE `auxiliar` (
  `nomSimbolo` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `auxiliar`
--

INSERT INTO `auxiliar` (`nomSimbolo`) VALUES
('../img/opciones/sinErupDerecha.png');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `auxiliarfinal`
--

CREATE TABLE `auxiliarfinal` (
  `nomSimbolo` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `auxiliarfinal`
--

INSERT INTO `auxiliarfinal` (`nomSimbolo`) VALUES
('../img/opciones1/checkeo.png');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `citas`
--

CREATE TABLE `citas` (
  `cita_id` int(11) NOT NULL,
  `cita_nroatencion` int(11) NOT NULL,
  `fecha_cita` date NOT NULL,
  `hora_cita` time NOT NULL,
  `medico_id` int(11) NOT NULL,
  `id_paciente` int(11) NOT NULL,
  `cita_estado` enum('PENDIENTE','CANCELADA','ATENDIDO') NOT NULL,
  `cita_descripcion` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `citas`
--

INSERT INTO `citas` (`cita_id`, `cita_nroatencion`, `fecha_cita`, `hora_cita`, `medico_id`, `id_paciente`, `cita_estado`, `cita_descripcion`) VALUES
(1, 1, '2021-09-09', '13:00:00', 6, 3, 'ATENDIDO', 'Atención para ver estado de diente'),
(2, 2, '2021-09-09', '19:00:00', 6, 18, 'ATENDIDO', 'Curación de diente'),
(3, 3, '2021-09-09', '22:00:00', 6, 25, 'ATENDIDO', 'revision de dientes'),
(4, 1, '2021-09-11', '16:00:00', 6, 22, 'ATENDIDO', 'Atención'),
(5, 2, '2021-09-11', '19:00:00', 6, 1, 'PENDIENTE', 'Atención'),
(6, 1, '2021-09-12', '16:00:00', 6, 2, 'PENDIENTE', 'Atención'),
(7, 1, '2021-09-13', '16:00:00', 6, 27, 'ATENDIDO', 'Revisión de dientes'),
(8, 1, '2021-09-15', '23:30:00', 6, 34, 'ATENDIDO', 'consulta endodontica'),
(9, 1, '2021-09-16', '16:00:00', 6, 22, 'ATENDIDO', 'Caries'),
(10, 1, '2021-09-17', '18:00:00', 6, 4, 'PENDIENTE', 'Limpieza dental'),
(11, 1, '2021-09-21', '15:30:00', 6, 4, 'PENDIENTE', 'Endodoncia'),
(12, 1, '2021-09-18', '16:00:00', 6, 1, 'ATENDIDO', 'Ortodoncia'),
(13, 1, '2021-09-26', '16:00:00', 6, 35, 'ATENDIDO', 'curación de diente molar'),
(14, 1, '2021-11-16', '15:00:00', 6, 16, 'PENDIENTE', 'Curaciòn'),
(15, 1, '2022-01-05', '20:18:00', 6, 16, 'PENDIENTE', 'Curación'),
(16, 1, '2023-09-17', '19:00:00', 6, 2, 'ATENDIDO', 'Dolor de diente');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `consulta`
--

CREATE TABLE `consulta` (
  `consulta_id` int(11) NOT NULL,
  `consulta_descripcion` varchar(255) DEFAULT NULL,
  `consulta_fecharegisro` date DEFAULT NULL,
  `consulta_diagnostico_presuntivo` text,
  `consulta_diagnostico_definitivo` text,
  `consulta_estatus` enum('ATENDIDO','PENDIENTE') DEFAULT NULL,
  `cita_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `consulta`
--

INSERT INTO `consulta` (`consulta_id`, `consulta_descripcion`, `consulta_fecharegisro`, `consulta_diagnostico_presuntivo`, `consulta_diagnostico_definitivo`, `consulta_estatus`, `cita_id`) VALUES
(1, 'Revisión de dientes', '2021-09-09', 'Revisión de dientes', 'Revisión de dientes', 'ATENDIDO', 1),
(2, 'Curación de diente', '2021-09-09', 'Curación de diente', 'Curación de diente con endodoncia y ortodoncia', 'ATENDIDO', 2),
(3, 'revision de dientes', '2021-09-09', 'revision de dientes', 'caries', 'ATENDIDO', 3),
(4, 'Atención para revisión', '2021-09-11', 'Atención para revisión', 'Revisión de dientes curados', 'ATENDIDO', 4),
(5, 'Revisión de dientes', '2021-09-13', 'Revisión de dientes', 'Revisión y curación de caries', 'ATENDIDO', 7),
(6, 'pieza con necrosis pulpar', '2021-09-15', 'periodontisis apical asintomatica', 'PAC', 'ATENDIDO', 8),
(7, 'Curación de caries', '2021-09-16', 'Curación de caries', 'Curación de caries con sellante', 'ATENDIDO', 9),
(8, 'Dolor de diente', '2021-09-18', 'Dolor de diente', 'Dolor de diente y sangrado de encias', 'ATENDIDO', 12),
(9, 'Curación', '2021-09-26', 'Curación', 'Curación de diente molar derecho por dolor', 'ATENDIDO', 13),
(10, 'Dolor de diente', '2023-09-17', 'Dolor y sangrado', 'Dolor, sangrado y caries', 'ATENDIDO', 16);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `controles`
--

CREATE TABLE `controles` (
  `controles_id` int(11) NOT NULL,
  `Nro_control` varchar(255) DEFAULT NULL,
  `Descripcion` varchar(255) DEFAULT NULL,
  `Fecha_Control` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `fua_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `controles`
--

INSERT INTO `controles` (`controles_id`, `Nro_control`, `Descripcion`, `Fecha_Control`, `fua_id`) VALUES
(1, 'CONTROL 01', 'curaciòn primer dientes cariado', '2021-09-10 03:01:47', 1),
(2, 'CONTROL 01', 'Aplicación de sellantes', '2021-09-13 16:46:01', 3),
(3, 'CONTROL 01', 'Primera curación', '2021-09-26 19:05:07', 9),
(4, 'CONTROL 01', 'Limpieza de los 2 dientes fracturados', '2023-09-17 20:46:43', 10);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_ingreso_gastos`
--

CREATE TABLE `detalle_ingreso_gastos` (
  `id_detalle` int(11) NOT NULL,
  `id_gastos` int(11) NOT NULL,
  `id_ingresos` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `detalle_tratamiento`
--

CREATE TABLE `detalle_tratamiento` (
  `id_detalle_tratamiento` int(11) NOT NULL,
  `Fecha` date NOT NULL,
  `Hora` time NOT NULL,
  `cantidad` int(11) DEFAULT NULL,
  `SubTotal` decimal(10,2) NOT NULL,
  `fua_id` int(11) DEFAULT NULL,
  `id_tratamiento` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `detalle_tratamiento`
--

INSERT INTO `detalle_tratamiento` (`id_detalle_tratamiento`, `Fecha`, `Hora`, `cantidad`, `SubTotal`, `fua_id`, `id_tratamiento`) VALUES
(1, '2021-09-10', '15:00:00', 4, '880.00', 1, 6),
(2, '2021-09-13', '10:00:00', 4, '880.00', 2, 6),
(3, '2021-09-13', '16:00:00', 2, '440.00', 3, 6),
(4, '2021-09-13', '16:00:00', 16, '3200.00', 3, 18),
(9, '2021-09-16', '16:00:00', 3, '660.00', 8, 6),
(10, '2021-09-26', '16:00:00', 2, '440.00', 9, 6),
(11, '2023-09-17', '19:00:00', 2, '400.00', 10, 19);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `fua`
--

CREATE TABLE `fua` (
  `id_fua` int(11) NOT NULL,
  `fecharegis_fua` date DEFAULT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `id_historia` int(11) DEFAULT NULL,
  `totaltratamiento` decimal(10,2) NOT NULL,
  `Observaciones` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `fua`
--

INSERT INTO `fua` (`id_fua`, `fecharegis_fua`, `id_consulta`, `id_historia`, `totaltratamiento`, `Observaciones`) VALUES
(1, '2021-09-09', 3, 46, '880.00', ''),
(2, '2021-09-11', 4, 44, '880.00', 'Se le realizara tratamiento con sellantes 4 en total'),
(3, '2021-09-13', 5, 48, '3640.00', 'Dos sellantes y ortodoncia'),
(8, '2021-09-16', 7, 44, '660.00', '3 sellantes para 3 cariados'),
(9, '2021-09-26', 9, 54, '440.00', '2 sellantes'),
(10, '2023-09-17', 10, 25, '400.00', 'pago en cuotas');

--
-- Disparadores `fua`
--
DELIMITER $$
CREATE TRIGGER `TR_INSERTAR_PAGO` AFTER INSERT ON `fua` FOR EACH ROW BEGIN
DECLARE monto decimal(10,2);
DECLARE saldopendiente decimal(10,2);
DECLARE fecha date;
DECLARE idpaciente int;


set @monto:=(SELECT totaltratamiento
FROM 	fua WHERE id_fua=(SELECT MAX(id_fua) FROM fua ));
set @saldopendiente:=(SELECT totaltratamiento
FROM 	fua WHERE id_fua=(SELECT MAX(id_fua) FROM fua));
set @fecha:=(SELECT fecharegis_fua
FROM 	fua WHERE id_fua=(SELECT MAX(id_fua) FROM fua));
set @idpaciente:=(SELECT pacientes.paciente_id FROM pacientes
INNER JOIN citas ON pacientes.paciente_id = citas.id_paciente
INNER JOIN consulta ON citas.cita_id = consulta.cita_id
INNER JOIN fua ON consulta.consulta_id = fua.id_consulta 
WHERE id_fua=(SELECT MAX(id_fua) FROM fua));
		
	
INSERT INTO precio_pactado(monto,saldo_pendiente,fecha_registro,id_paciente,estado,descripcion)VALUES
(@monto,@saldopendiente,@fecha,@idpaciente,'PENDIENTE',' ');
		
	END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `gasto`
--

CREATE TABLE `gasto` (
  `id_gasto` int(11) NOT NULL,
  `tipo_gasto` enum('ALQUILER','INSTRUMENTO','MATERIAL') DEFAULT NULL,
  `gasto` varchar(255) NOT NULL,
  `gasto_cantidad` int(11) DEFAULT NULL,
  `gasto_monto` decimal(10,2) DEFAULT NULL,
  `gasto_fecharegis` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `gasto`
--

INSERT INTO `gasto` (`id_gasto`, `tipo_gasto`, `gasto`, `gasto_cantidad`, `gasto_monto`, `gasto_fecharegis`) VALUES
(1, 'INSTRUMENTO', 'Guantes quirurjicos', 5, '50.00', '2021-09-06'),
(2, 'ALQUILER', 'Pago de alquiler mes de Setiembre', 1, '800.00', '2021-09-07'),
(3, 'INSTRUMENTO', 'Guantes quirurjico', 10, '200.00', '2021-09-08'),
(4, 'ALQUILER', 'Pago de alquiler', 1, '800.00', '2021-09-08'),
(5, 'INSTRUMENTO', 'Bisturíes dentales.\n', 4, '1200.00', '2021-09-09'),
(6, 'MATERIAL', 'Radiografías digitales.\n', 10, '1300.00', '2021-09-09'),
(7, 'MATERIAL', 'guantes quirurgicos', 15, '150.00', '2021-09-09'),
(8, 'INSTRUMENTO', 'Fórceps de extracción dental.\n', 1, '100.00', '2021-09-09'),
(9, 'MATERIAL', 'guantes desechables', 10, '100.00', '2021-09-09'),
(10, 'INSTRUMENTO', 'toalla', 1, '50.00', '2021-09-09'),
(11, 'MATERIAL', 'algodon', 2, '50.00', '2021-09-09'),
(12, 'MATERIAL', 'KIT DE RESINA', 1, '900.00', '2021-09-15'),
(13, 'MATERIAL', 'guantes quirurjicos', 2, '30.00', '2021-09-26');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `historia`
--

CREATE TABLE `historia` (
  `historia_id` int(11) NOT NULL,
  `nro_historia` varchar(10) NOT NULL,
  `ocupacion` varchar(255) DEFAULT NULL,
  `estado_civil` varchar(20) DEFAULT NULL,
  `Raza` varchar(25) DEFAULT NULL,
  `grado_instruccion` varchar(25) DEFAULT NULL,
  `religion` varchar(25) DEFAULT NULL,
  `lugar_procedencia` varchar(255) DEFAULT NULL,
  `nombre_ape_acompañante` varchar(255) DEFAULT NULL,
  `enfermedad_actual` varchar(255) DEFAULT NULL,
  `sig_sintomas_principales` varchar(255) DEFAULT NULL,
  `funciones_biologicas` varchar(255) DEFAULT NULL,
  `antecedentes` varchar(255) DEFAULT NULL,
  `antecedentes_familiares` varchar(255) DEFAULT NULL,
  `tipo_de_enfermedad` varchar(255) DEFAULT NULL,
  `relato_cronologico` varchar(255) DEFAULT NULL,
  `antecedentes_personales` varchar(255) DEFAULT NULL,
  `presion_arterial` varchar(10) DEFAULT NULL,
  `frecuencia_cardiaca` varchar(10) DEFAULT NULL,
  `frecuencia_respiratoria` varchar(10) DEFAULT NULL,
  `pulso` varchar(10) DEFAULT NULL,
  `temperatura` varchar(10) DEFAULT NULL,
  `descripcion_examen` text,
  `hilo_dental` char(2) NOT NULL,
  `dolor_pieza_dental` char(2) NOT NULL,
  `mal_olor_sabor` char(2) NOT NULL,
  `id_paciente` int(11) NOT NULL,
  `historia_fecharegistro` date NOT NULL,
  `historia_fechamodificacion` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `historia`
--

INSERT INTO `historia` (`historia_id`, `nro_historia`, `ocupacion`, `estado_civil`, `Raza`, `grado_instruccion`, `religion`, `lugar_procedencia`, `nombre_ape_acompañante`, `enfermedad_actual`, `sig_sintomas_principales`, `funciones_biologicas`, `antecedentes`, `antecedentes_familiares`, `tipo_de_enfermedad`, `relato_cronologico`, `antecedentes_personales`, `presion_arterial`, `frecuencia_cardiaca`, `frecuencia_respiratoria`, `pulso`, `temperatura`, `descripcion_examen`, `hilo_dental`, `dolor_pieza_dental`, `mal_olor_sabor`, `id_paciente`, `historia_fecharegistro`, `historia_fechamodificacion`) VALUES
(16, 'OC-00001', 'Profesor', 'Soltero', 'mestizo', 'Superior', '', 'Abancay', 'ninguno', 'ninguno', 'ninguno', 'ninguno', 'ninguno', 'ninguno', 'ninguno', 'ninguno', 'ninguno', '110', 'Normal', 'Normal', 'Normal', '36', 'El paciente esta bien', 'SI', 'NO', 'NO', 1, '2021-07-30', '2021-09-08'),
(25, 'OC-00002', 'Profesora', '', 'Trigeña', 'Superior', '', 'Cusco', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo bien', 'SI', 'NO', 'NO', 2, '2021-07-31', '2021-09-08'),
(26, 'OC-00003', 'Ingeniero', 'Soltero', 'Trigeño', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo bien', 'NO', 'NO', 'NO', 3, '2021-07-31', '2021-09-08'),
(27, 'OC-00004', 'Secretaria', 'Soltero', 'Trigeña', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo okey', 'SI', 'NO', 'NO', 4, '2021-07-31', '2021-09-08'),
(28, 'OC-00005', 'Ama de casa', 'Soltero', 'Morena', 'Secundaria', '', 'Grau', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo Bien', 'SI', 'NO', 'SI', 5, '2021-07-31', '2021-09-08'),
(29, 'OC-00006', 'Administrador', 'Soltero', 'Moreno', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo Bien', 'SI', 'NO', 'NO', 6, '2021-07-31', '2021-09-08'),
(30, 'OC-00007', 'Chofer', 'Soltero', 'Normal', 'Secundaria', 'Católico', 'Ica', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo bien', 'NO', 'SI', 'SI', 7, '2021-07-31', '2021-09-08'),
(31, 'OC-00008', 'Contadora', '', 'Blanca', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'Todo Bien', 'SI', 'SI', 'SI', 8, '2021-07-31', '2021-09-08'),
(32, 'OC-00009', 'Chofer de taxi', 'Soltero', 'Blanco', 'Secundaria', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '35.6', 'Todo bien', 'SI', 'SI', 'NO', 9, '2021-07-31', '2021-09-08'),
(33, 'OC-00010', 'Medico', 'Casado', 'Moreno', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '34.6', 'Perfecto para los tratamientos', 'NO', 'NO', 'SI', 10, '2021-07-31', '2021-09-08'),
(34, 'OC-00011', 'Profesor', 'Casado', 'Trigeño', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.3', 'Todo bien', 'SI', 'SI', 'NO', 11, '2021-07-31', '2021-09-08'),
(35, 'OC-00012', 'Entrenador personal', 'Soltero', 'Trigeño', 'Secundaria', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '35.8', 'En buen estado general', 'NO', 'SI', 'SI', 12, '2021-07-31', '2021-09-08'),
(36, 'OC-00013', 'Ingeniera', 'Casado', 'Morena', 'Superior', 'Católico', 'Cusco', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '35.2', 'Todo bien', 'NO', 'NO', 'SI', 13, '2021-07-31', '2021-09-08'),
(37, 'OC-00014', 'Docente de Universidad', 'Viudo', 'Mestiza', 'Superior', 'Católico', 'Lima', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.1', 'Perfecto para los tratamientos', 'SI', 'NO', 'NO', 14, '2021-07-31', '2021-09-08'),
(38, 'OC-00015', 'Odontologa', 'Soltero', 'Blanca', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.3', 'Todo bien', 'SI', 'NO', 'NO', 15, '2021-07-31', '2021-09-08'),
(39, 'OC-00016', 'Docente universitaria', 'Soltero', 'Blanca', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'Todo bien', 'SI', 'NO', 'NO', 16, '2021-08-01', '2021-09-08'),
(40, 'OC-00017', 'Mecanico', 'Soltero', 'Trigeño', 'Secundaria', 'Cristiano', 'Lima', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '35.6', 'Todo bien', 'SI', 'SI', 'SI', 18, '2021-08-01', '2021-09-08'),
(41, 'OC-00018', 'Profesora', 'Soltero', 'Blanco', 'Superior', 'Cristiano', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'Se le puede aplicar anestesia local', 'SI', 'NO', 'NO', 19, '2021-08-02', '0000-00-00'),
(42, 'OC-00019', 'Etudiante', 'Soltero', 'Blanco', 'Superior', 'Cristiano', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'Todo bien', 'SI', 'SI', 'NO', 20, '2021-08-17', '0000-00-00'),
(43, 'OC-00020', 'Estudiante', 'Soltero', 'Trigeño', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'Perfecto para aplicar anestecia', 'NO', 'NO', 'SI', 21, '2021-08-30', '2021-09-08'),
(44, 'OC-00021', 'Odonologa', 'Casado', 'Blanco', 'Superior', '', 'Abancay', 'Jersson Jorge Corilla Miranda', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', '', '', '90/60', '70', '19', '75', '36', 'En buen estado general', 'SI', 'NO', 'NO', 22, '2021-09-05', '2021-09-08'),
(45, 'OC-00022', 'Estudiante', 'Soltero', 'Mestizo', 'Superior', 'Cristiano', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'En perfectas condiciones', 'SI', 'NO', 'NO', 24, '2021-09-08', '0000-00-00'),
(46, 'OC-00023', 'Docente', 'Casado', 'Mestiza', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'normal', 'normal', 'normal', 'normal', '36', 'Se encuentra en buen estado de salud', 'SI', 'SI', 'NO', 25, '2021-09-09', '0000-00-00'),
(47, 'OC-00024', 'Chofer', 'Soltero', 'Mestizo', 'Superior', 'Católico', 'Huancarama', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', ' Normal', 'Normal', 'Normal', '36', 'Están bien para la anestesia', 'SI', 'NO', 'NO', 23, '2021-09-09', '0000-00-00'),
(48, 'OC-00025', 'Estudiante', 'Soltero', 'Mestizo', 'Pre escolar', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'En perfectas condicones', 'SI', 'NO', 'NO', 27, '2021-09-11', '0000-00-00'),
(49, 'OC-00026', 'Estudiante', 'Soltero', 'Blanco', 'Superior', 'Católico', 'Cusco', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36', 'En buen estado', 'NO', 'SI', 'SI', 29, '2021-09-11', '0000-00-00'),
(50, 'OC-00027', 'Docente', 'Soltero', 'Mestiza', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normla', 'Normal', 'Normal', '35.6', 'En buen estado', 'NO', 'NO', 'NO', 30, '2021-09-11', '0000-00-00'),
(51, 'OC-00028', 'Ingeniero', 'Soltero', 'Mestizo', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Nomal', 'Normal', 'Normal', '36', 'En buen estado', 'SI', 'SI', 'NO', 31, '2021-09-13', '0000-00-00'),
(52, 'OC-00029', 'Chofer', 'Soltero', 'Blanco', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'En buen estado', 'SI', 'NO', 'NO', 32, '2021-09-13', '0000-00-00'),
(53, 'OC-00030', 'Estudiante ', 'Soltero', 'mestizo', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'ninguna', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', '90/60', '86', '20', '76', '36', 'paciente en aparente buen estado general ', 'SI', 'SI', 'NO', 34, '2021-09-15', '2021-09-18'),
(54, 'OC-00031', 'Estudiante', 'Casado', 'Mestizo', 'Superior', 'Católico', 'Abancay', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'En perfectas condiciones', 'NO', 'SI', 'NO', 35, '2021-09-26', '2021-10-04'),
(55, 'OC-00032', 'Docencia', 'Casado', 'Mestizo', 'Superior', 'Católico', 'Grau', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Ninguno', 'Normal', 'Normal', 'Normal', 'Normal', '36.5', 'En buen estado', 'SI', 'NO', 'NO', 36, '2021-10-02', '2021-10-02');

--
-- Disparadores `historia`
--
DELIMITER $$
CREATE TRIGGER `Generar_codigo` BEFORE INSERT ON `historia` FOR EACH ROW BEGIN
declare siguiente_codigo int;
set siguiente_codigo=(SELECT IFNULL(MAX(CONVERT(SUBSTRING(nro_historia,5),signed INTEGER)),0)FROM historia)+1;
set new.nro_historia=CONCAT('OC-',LPAD(siguiente_codigo,5,0));
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `medico`
--

CREATE TABLE `medico` (
  `medico_id` int(11) NOT NULL,
  `medico_dni` char(9) NOT NULL,
  `COP` varchar(10) NOT NULL,
  `medico_nombre` varchar(50) NOT NULL,
  `medico_apellidos` varchar(50) NOT NULL,
  `medico_direccion` text NOT NULL,
  `medico_celular` char(9) NOT NULL,
  `medico_sexo` varchar(10) NOT NULL,
  `id_usuario` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `medico`
--

INSERT INTO `medico` (`medico_id`, `medico_dni`, `COP`, `medico_nombre`, `medico_apellidos`, `medico_direccion`, `medico_celular`, `medico_sexo`, `id_usuario`) VALUES
(6, '45599242', '39392', 'Yessica', 'Salazar Collavino', 'Jr. Nicolás de Piérola N° 107', '993854005', 'Femenino', 34);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pacientes`
--

CREATE TABLE `pacientes` (
  `paciente_id` int(11) NOT NULL,
  `dni_paci` varchar(8) NOT NULL,
  `nombres_paci` varchar(50) NOT NULL,
  `apellidos_paci` varchar(50) NOT NULL,
  `sexo_paci` varchar(10) NOT NULL,
  `fecha_nacimiento` date DEFAULT NULL,
  `lugar_nacimiento` varchar(255) DEFAULT NULL,
  `edad` int(11) NOT NULL,
  `celular_paci` varchar(9) DEFAULT NULL,
  `direccion_paci` text,
  `estado` enum('SI','NO') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `pacientes`
--

INSERT INTO `pacientes` (`paciente_id`, `dni_paci`, `nombres_paci`, `apellidos_paci`, `sexo_paci`, `fecha_nacimiento`, `lugar_nacimiento`, `edad`, `celular_paci`, `direccion_paci`, `estado`) VALUES
(1, '89765421', 'Jose Luis', 'Camacho Valencia', 'Masculino', '1990-08-14', 'Abancay', 31, '901456200', 'Jr. Cusco N° 344', 'SI'),
(2, '03100256', 'Andrea', 'Valverde Ruiz', 'Femenino', '1982-04-12', 'Abancay', 39, '920004521', 'Av. Abancay N° 355', 'SI'),
(3, '22224515', 'Cristhian', 'Cahuana Valverde', 'Femenino', '1991-01-12', 'Abancay', 30, '952145207', 'Av. Arequipa N° 767', 'SI'),
(4, '09747535', 'Celia', 'Miranda Munguia', 'Femenino', '1972-01-24', 'Huancayo', 49, '988505523', 'Jr. Nicolás de Piérola N° 105', 'SI'),
(5, '54126478', 'Yesenia', 'Sanchez Huaman', 'Femenino', '1992-09-12', 'Andahuaylas', 28, '945222320', 'Av. Perú N° 612', 'SI'),
(6, '31005474', 'Jorge Antonio', 'Valdivia Chavez', 'Masculino', '1975-11-10', 'Cusco', 45, '945621745', 'Av. Ayacucho S/N', 'SI'),
(7, '65412354', 'Rodolfo', 'Miranda Munguia', 'Masculino', '1982-12-31', 'Cusco', 38, '985654123', 'Av Canada N° 233', 'SI'),
(8, '56234587', 'Adriana', 'Farfan Chavez', 'Femenino', '1996-05-01', 'Andahuaylas', 25, '985412358', 'Av, Circunvalación S/N', 'SI'),
(9, '23014578', 'William', 'Miranda Munguia', 'Masculino', '1980-09-24', 'Lima', 40, '975412355', 'Av. Malvinas N° 233', 'SI'),
(10, '52647821', 'Jhonathan', 'Villafuerte Arias', 'Masculino', '2000-09-24', 'Andahuaylas', 20, '923014587', 'Jr. Huancavelica N° 678', 'SI'),
(11, '84521458', 'Luis', 'Camacho Rodriguez', 'Masculino', '1985-02-22', 'Andahuaylas', 36, '954124517', 'Av. Condebamba S/N', 'SI'),
(12, '25632102', 'Enderson', 'Palomino Donayres', 'Masculino', '1988-09-25', 'Cusco', 32, '953214852', 'Av. Circunvalación N° 434 ', 'SI'),
(13, '34567898', 'Maria', 'Rupa Gutierrez', 'Femenino', '1980-02-23', 'Lima', 41, '925654123', 'Av. Canada N° 233', 'SI'),
(14, '89654785', 'Gisela', 'Romero Vilchez', 'Femenino', '2000-09-24', 'Andahuaylas', 20, '952314569', 'Av. Diaz Bárcenas N.º 243', 'SI'),
(15, '12453458', 'Maria', 'Bellido Rojas', 'Femenino', '1988-08-11', 'Andahuaylas', 33, '956321457', 'Av. Elías N° 116', 'SI'),
(16, '20156874', 'Jhohana', 'Gonzales Huaman', 'Femenino', '2000-09-22', 'Lima', 20, '925000125', 'Av. Arequipa N° 323', 'SI'),
(18, '02145849', 'José Luis', 'Mondalgo Céspedes', 'Masculino', '2000-07-22', 'Andahuaylas', 21, '922991616', 'Av. Núñez N° 323', 'SI'),
(19, '84848484', 'Luciana', 'Pilco Yabar', 'Femenino', '1993-06-14', 'Cusco', 28, '959192929', 'Av. Ayacucho N° 322', 'SI'),
(20, '88881181', 'Elias', 'Carrion Umeres', 'Masculino', '1990-03-12', 'Lima', 31, '999891891', 'Av. 28 de Abril N° 232', 'SI'),
(21, '48115151', 'Alexander', 'Camacho Rodriguez', 'Masculino', '1990-04-02', 'Cusco', 31, '911811818', 'Urb. Alcides Carrión S/N', 'SI'),
(22, '45599242', 'Yessica', 'Salazar Collavino', 'Femenino', '1980-01-12', 'Lima', 41, '993854005', 'Jr Nicolás de Piérola ', 'SI'),
(23, '52526296', 'Joel', 'Gonzales Huancacuri', 'Masculino', '1999-07-14', 'Abancay', 22, '951565116', 'Jr Nicaragua N° 333', 'SI'),
(24, '31044054', 'Wilfredo', 'Carrión Umeres', 'Masculino', '1977-11-11', 'Abancay', 22, '932381391', 'Jr. 28 de Abril 234', 'SI'),
(25, '31005478', 'Dayana', 'Altamirano Medrano', 'Femenino', '1984-09-24', 'Huanuco', 43, '983265445', 'jr. Nicaragua 205 Huanuco', 'SI'),
(27, '98566191', 'Juan Manuel', 'Farfán Saavedra', 'Masculino', '1996-09-10', 'Abancay', 36, '962606060', 'Jr. Lima N° 337', 'SI'),
(29, '32423233', 'Andrees', 'Granda Sauñe', 'Masculino', '1995-08-12', 'Abancay', 25, '926026929', 'Av. Prado Alto S/N', 'SI'),
(30, '92266262', 'Luciana', 'Jimenez Sanchez', 'Femenino', '1990-09-12', 'Cusco', 26, '989655556', 'Av. Abancay S/N', 'SI'),
(31, '95959229', 'Enderson', 'Garay Juarez', 'Masculino', '1990-05-20', 'Cusco', 31, '992929229', 'Jr. Canada N° 912', 'SI'),
(32, '26262626', 'Julio', 'Valverde Sanchez', 'Masculino', '2000-01-10', 'Abancay', 31, '926226262', 'Av. Diaz Bárcenas N° 331', 'SI'),
(34, '72646121', 'Jersson', 'Corilla Miranda', 'Masculino', '1995-07-14', 'Abancay', 33, '918654046', 'Av Canadá\nJr.nicolas De Pierola', 'SI'),
(35, '45611515', 'Daniel', 'Cruz Carrasco', 'Masculino', '2000-03-25', 'Abancay', 26, '985515111', 'Av. Abancay S/N', 'SI'),
(36, '95262626', 'Anahid', 'Gonzales Davila', 'Femenino', '1996-02-12', 'Abancay', 21, '992126162', 'Jr. Chalhuanca S/N', 'SI');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `pagos`
--

CREATE TABLE `pagos` (
  `id_pago` int(11) NOT NULL,
  `fechar_regis` date DEFAULT NULL,
  `monto_pago` decimal(10,2) DEFAULT NULL,
  `precio_pactado_id` int(11) DEFAULT NULL,
  `saldo` decimal(10,2) DEFAULT NULL,
  `saldoanterior` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `pagos`
--

INSERT INTO `pagos` (`id_pago`, `fechar_regis`, `monto_pago`, `precio_pactado_id`, `saldo`, `saldoanterior`) VALUES
(1, '2021-09-09', '200.00', 1, '680.00', '880.00'),
(2, '2021-09-09', '680.00', 1, '0.00', '680.00'),
(3, '2021-09-10', '500.00', 2, '0.00', '500.00'),
(4, '2021-09-12', '380.00', 3, '500.00', '880.00'),
(5, '2021-09-15', '1000.00', 4, '2640.00', '3640.00'),
(6, '2021-09-20', '200.00', 9, '460.00', '660.00'),
(7, '2021-09-26', '100.00', 10, '340.00', '440.00'),
(8, '2022-01-03', '340.00', 10, '0.00', '340.00'),
(9, '2023-09-17', '200.00', 11, '200.00', '400.00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `precio_pactado`
--

CREATE TABLE `precio_pactado` (
  `id_precio_pactado` int(11) NOT NULL,
  `monto` decimal(10,2) DEFAULT NULL,
  `saldo_pendiente` decimal(10,2) DEFAULT NULL,
  `fecha_registro` date DEFAULT NULL,
  `id_paciente` int(11) DEFAULT NULL,
  `estado` enum('PENDIENTE','CANCELADO') DEFAULT NULL,
  `descripcion` varchar(500) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1;

--
-- Volcado de datos para la tabla `precio_pactado`
--

INSERT INTO `precio_pactado` (`id_precio_pactado`, `monto`, `saldo_pendiente`, `fecha_registro`, `id_paciente`, `estado`, `descripcion`) VALUES
(1, '880.00', '0.00', '2021-09-09', 25, 'CANCELADO', ' '),
(2, '500.00', '0.00', '2021-09-10', 2, 'CANCELADO', ''),
(3, '880.00', '500.00', '2021-09-11', 22, 'PENDIENTE', ' '),
(4, '3640.00', '2640.00', '2021-09-13', 27, 'PENDIENTE', ' '),
(9, '660.00', '460.00', '2021-09-16', 22, 'PENDIENTE', ' '),
(10, '440.00', '0.00', '2021-09-26', 35, 'CANCELADO', ' '),
(11, '400.00', '200.00', '2023-09-17', 2, 'PENDIENTE', ' ');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `servicios`
--

CREATE TABLE `servicios` (
  `servicio_id` int(11) NOT NULL,
  `nombre_servi` varchar(255) NOT NULL,
  `descripcion_servi` text NOT NULL,
  `estatus_servi` enum('ACTIVO','INACTIVO') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `servicios`
--

INSERT INTO `servicios` (`servicio_id`, `nombre_servi`, `descripcion_servi`, `estatus_servi`) VALUES
(1, 'Rehabilitación Oral', 'Es la parte de la odontología encargada de la restauración', 'ACTIVO'),
(2, 'Operatoria', 'Operatoria en dientes molares', 'ACTIVO'),
(3, 'Endodoncia', 'Endodoncia con resina', 'ACTIVO'),
(4, 'Radiografìa', 'radiografía premolar', 'ACTIVO'),
(14, 'Periodoncia', 'Periodoncia oral', 'ACTIVO'),
(15, 'Ortodoncia', 'Ortodoncia Oral', 'ACTIVO'),
(16, 'Cirugia', 'Cirugia oral', 'ACTIVO'),
(37, 'Implantología oral', 'Colocación de implantes dentales de titanio insertados en los maxilares.', 'ACTIVO'),
(38, 'Odontología estética o cosmética', 'soluciona problemas relacionados con la armonía estética', 'ACTIVO'),
(39, 'Odontología preventiva', 'Se utilizan selladores de fosas y fisuras, limpiezas dentales,etc.', 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_imagendiente`
--

CREATE TABLE `tbl_imagendiente` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `consulta_id` int(11) NOT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_imagendiente`
--

INSERT INTO `tbl_imagendiente` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `consulta_id`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '4', '../img/imgDientes/18.png', '../img/imgDientes/17.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_imagendientefinal`
--

CREATE TABLE `tbl_imagendientefinal` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `consulta_id` int(11) NOT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_imagendientefinal`
--

INSERT INTO `tbl_imagendientefinal` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `consulta_id`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '4', '../img/imgDientes/18.png', '../img/imgDientes/17.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_imagendiente_aux`
--

CREATE TABLE `tbl_imagendiente_aux` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `consulta_id` int(11) NOT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_imagendiente_aux`
--

INSERT INTO `tbl_imagendiente_aux` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `consulta_id`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '4', '../img/imgDientes/18.png', '../img/imgDientes/17.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_imagendiente_auxfinal`
--

CREATE TABLE `tbl_imagendiente_auxfinal` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `consulta_id` int(11) NOT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_imagendiente_auxfinal`
--

INSERT INTO `tbl_imagendiente_auxfinal` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `consulta_id`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '4', '../img/imgDientes/18.png', '../img/imgDientes/17.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 19618411, 'spabon', '0000-00-00 00:00:00', '0000-00-00 00:00:00');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_monitor`
--

CREATE TABLE `tbl_monitor` (
  `id` int(11) NOT NULL,
  `datoMonitor` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Volcado de datos para la tabla `tbl_monitor`
--

INSERT INTO `tbl_monitor` (`id`, `datoMonitor`) VALUES
(1, 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_monitorfinal`
--

CREATE TABLE `tbl_monitorfinal` (
  `id` int(11) NOT NULL,
  `datoMonitor` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_monitorfinal`
--

INSERT INTO `tbl_monitorfinal` (`id`, `datoMonitor`) VALUES
(1, 0);

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_odontograma_paciente`
--

CREATE TABLE `tbl_odontograma_paciente` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_odontograma_paciente`
--

INSERT INTO `tbl_odontograma_paciente` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `id_consulta`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '4', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 3, '4 dientes caridos', '', '2021-09-10 02:58:21'),
(1, '1', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesmanchablanca.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '4', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 4, '', '', '2021-09-11 20:16:34'),
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '4', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '10', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', '../img/opciones/procedimientoRealizado.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 5, 'dos cariados y una ortodoncia removible', 'dos cariados y una ortodoncia removible', '2021-09-13 16:44:12'),
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '4', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 7, '', '', '2021-09-16 18:20:45'),
(1, '1', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesmanchablanca.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '4', '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 9, 'dos dientes cariados', 'dos dientes cariados', '2021-09-26 19:03:01'),
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '4', '../img/opciones/sinErupCentro.png', '../img/opciones/sinErupDerecha.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 10, '', '', '2023-09-17 20:44:26'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 10, '', '', '2023-09-17 20:44:26');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_odontograma_pacientefinal`
--

CREATE TABLE `tbl_odontograma_pacientefinal` (
  `idRegistro` int(11) NOT NULL,
  `idimagen` varchar(20) NOT NULL,
  `img1` text NOT NULL,
  `img2` text NOT NULL,
  `img3` text NOT NULL,
  `img4` text NOT NULL,
  `img5` text NOT NULL,
  `img6` text NOT NULL,
  `img7` text NOT NULL,
  `img8` text NOT NULL,
  `img9` text NOT NULL,
  `img10` text NOT NULL,
  `img11` text NOT NULL,
  `img12` text NOT NULL,
  `img13` text NOT NULL,
  `img14` text NOT NULL,
  `img15` text NOT NULL,
  `img16` text NOT NULL,
  `id_consulta` int(11) DEFAULT NULL,
  `especificaciones` text NOT NULL,
  `observaciones` text,
  `fechaRegDelSistema` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tbl_odontograma_pacientefinal`
--

INSERT INTO `tbl_odontograma_pacientefinal` (`idRegistro`, `idimagen`, `img1`, `img2`, `img3`, `img4`, `img5`, `img6`, `img7`, `img8`, `img9`, `img10`, `img11`, `img12`, `img13`, `img14`, `img15`, `img16`, `id_consulta`, `especificaciones`, `observaciones`, `fechaRegDelSistema`) VALUES
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '4', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 3, 'se puso sellantes en los dientes cariados', 'se puso sellantes', '2021-09-10 03:00:05'),
(1, '1', '../img/opciones/sellante.png', '../img/opciones/sellante.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/opciones/sellante.png', '../img/opciones/sellante.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '4', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 4, 'sellantes en los 4 dientes cariados', 'sellantes en los 4 dientes cariados', '2021-09-11 20:17:07'),
(1, '1', '../img/opciones/sellante.png', '../img/opciones/sellante.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '4', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 5, 'Se le puso dos sellantes para los cariados', 'Se le puso dos sellantes para los cariados', '2021-09-13 16:44:38'),
(1, '1', '../img/opciones/sellante.png', '../img/opciones/sellante.png', '../img/opciones/sellante.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '4', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteCentro.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 7, '', '', '2021-09-16 18:21:02'),
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '4', '../img/opciones1/checkeo.png', '../img/opciones1/checkeo.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 9, 'procedimiento realizado en 2 dientes cariados', 'procedimiento realizado en 2 dientes cariados', '2021-09-26 19:03:24'),
(1, '1', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '2', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '3', '../img/imgDientes/numeros/num18.png', '../img/imgDientes/numeros/num17.png', '../img/imgDientes/numeros/num16.png', '../img/imgDientes/numeros/num15.png', '../img/imgDientes/numeros/num14.png', '../img/imgDientes/numeros/num13.png', '../img/imgDientes/numeros/num12.png', '../img/imgDientes/numeros/num11.png', '../img/imgDientes/numeros/num21.png', '../img/imgDientes/numeros/num22.png', '../img/imgDientes/numeros/num23.png', '../img/imgDientes/numeros/num24.png', '../img/imgDientes/numeros/num25.png', '../img/imgDientes/numeros/num26.png', '../img/imgDientes/numeros/num27.png', '../img/imgDientes/numeros/num28.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '4', '../img/opciones1/checkeo.png', '../img/opciones1/checkeo.png', '../img/imgDientes/16.png', '../img/imgDientes/15.png', '../img/imgDientes/14.png', '../img/imgDientes/13.png', '../img/imgDientes/12.png', '../img/imgDientes/11.png', '../img/imgDientes/21.png', '../img/imgDientes/22.png', '../img/imgDientes/23.png', '../img/imgDientes/24.png', '../img/imgDientes/25.png', '../img/imgDientes/26.png', '../img/imgDientes/27.png', '../img/imgDientes/28.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '5', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num55.png', '../img/imgDientes/numeros/num54.png', '../img/imgDientes/numeros/num53.png', '../img/imgDientes/numeros/num52.png', '../img/imgDientes/numeros/num51.png', '../img/imgDientes/numeros/num61.png', '../img/imgDientes/numeros/num62.png', '../img/imgDientes/numeros/num63.png', '../img/imgDientes/numeros/num64.png', '../img/imgDientes/numeros/num65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '6', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/55.png', '../img/imgDientes/54.png', '../img/imgDientes/53.png', '../img/imgDientes/52.png', '../img/imgDientes/51.png', '../img/imgDientes/61.png', '../img/imgDientes/62.png', '../img/imgDientes/63.png', '../img/imgDientes/64.png', '../img/imgDientes/65.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '7', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/numeros/num85.png', '../img/imgDientes/numeros/num84.png', '../img/imgDientes/numeros/num83.png', '../img/imgDientes/numeros/num82.png', '../img/imgDientes/numeros/num81.png', '../img/imgDientes/numeros/num71.png', '../img/imgDientes/numeros/num72.png', '../img/imgDientes/numeros/num73.png', '../img/imgDientes/numeros/num74.png', '../img/imgDientes/numeros/num75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '8', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/85.png', '../img/imgDientes/84.png', '../img/imgDientes/83.png', '../img/imgDientes/82.png', '../img/imgDientes/81.png', '../img/imgDientes/71.png', '../img/imgDientes/72.png', '../img/imgDientes/73.png', '../img/imgDientes/74.png', '../img/imgDientes/75.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '9', '../img/imgDientes/numeros/num48.png', '../img/imgDientes/numeros/num47.png', '../img/imgDientes/numeros/num46.png', '../img/imgDientes/numeros/num45.png', '../img/imgDientes/numeros/num44.png', '../img/imgDientes/numeros/num43.png', '../img/imgDientes/numeros/num42.png', '../img/imgDientes/numeros/num41.png', '../img/imgDientes/numeros/num31.png', '../img/imgDientes/numeros/num32.png', '../img/imgDientes/numeros/num33.png', '../img/imgDientes/numeros/num34.png', '../img/imgDientes/numeros/num35.png', '../img/imgDientes/numeros/num36.png', '../img/imgDientes/numeros/num37.png', '../img/imgDientes/numeros/num38.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '10', '../img/imgDientes/48.png', '../img/imgDientes/47.png', '../img/imgDientes/46.png', '../img/imgDientes/45.png', '../img/imgDientes/44.png', '../img/imgDientes/43.png', '../img/imgDientes/42.png', '../img/imgDientes/41.png', '../img/imgDientes/31.png', '../img/imgDientes/32.png', '../img/imgDientes/33.png', '../img/imgDientes/34.png', '../img/imgDientes/35.png', '../img/imgDientes/36.png', '../img/imgDientes/37.png', '../img/imgDientes/38.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '11', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', '../img/imgDientes/2.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12'),
(1, '12', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', '../img/imgDientes/1.png', 10, 'Dientes curados correctamente', 'Revisar dientes cada 6 meses', '2023-09-17 20:45:12');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_simbologia`
--

CREATE TABLE `tbl_simbologia` (
  `idRegistroImg` int(11) NOT NULL,
  `imagen1` varchar(100) DEFAULT NULL,
  `imagen2` varchar(100) DEFAULT NULL,
  `imagen3` varchar(100) DEFAULT NULL,
  `imagen4` varchar(100) DEFAULT NULL,
  `imagen5` varchar(100) DEFAULT NULL,
  `imagen6` varchar(100) DEFAULT NULL,
  `imagen7` varchar(100) DEFAULT NULL,
  `imagen8` varchar(100) DEFAULT NULL,
  `imagen9` varchar(100) DEFAULT NULL,
  `imagen10` varchar(100) DEFAULT NULL,
  `imagen11` varchar(100) DEFAULT NULL,
  `imagen12` varchar(100) DEFAULT NULL,
  `imagen13` varchar(100) DEFAULT NULL,
  `imagen14` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Volcado de datos para la tabla `tbl_simbologia`
--

INSERT INTO `tbl_simbologia` (`idRegistroImg`, `imagen1`, `imagen2`, `imagen3`, `imagen4`, `imagen5`, `imagen6`, `imagen7`, `imagen8`, `imagen9`, `imagen10`, `imagen11`, `imagen12`, `imagen13`, `imagen14`) VALUES
(1, '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoDerecha.png', '../img/opciones/cariadoInferior.png', '../img/opciones/cariadoIzquierda.png', '../img/opciones/cariadoSuperior.png', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesdentalesmalte.png', '../img/opciones/cariesdentaldentina.png', '../img/opciones/cariescompromisodepulpa.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(8, '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteDerecho.png', '../img/opciones/sellantePresenteAbajo.png', '../img/opciones/sellantePresenteizquierda.png', '../img/opciones/sellantePresenteArriba.png', '../img/opciones/sellante.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(7, '../img/opciones/sellanteIndicaCentro.png', '../img/opciones/sellanteIndicadoAbajo.png', '../img/opciones/sellanteIndicadoArriba.png', '../img/opciones/sellanteIndicadoDerecha.png', '../img/opciones/sellanteIndicadoIzquierda.png', '../img/opciones/sellanterojo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(5, '../img/opciones/sinErupCentro.png', '../img/opciones/sinErupDerecha.png', '../img/opciones/sinErupAbajo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(4, '../img/opciones/exodonciaSimpleCentro.png', '../img/opciones/exodonciaSimpleDerecha.png', '../img/opciones/exodonciaSimpleAbajo.png', '../img/opciones/exodonciaSimpleIzquierda.png', '../img/opciones/exodonciaSimpleArriba.png', '../img/opciones/restauraciondefinitiva4.png', '../img/opciones/restauraciondefinitiva3.png', '../img/opciones/amalgamadental.png', '../img/opciones/resina.png', '../img/opciones/ionometrodevidrio.png', '../img/opciones/incrustacionmetalica.png', '../img/opciones/incrustacionestetica.png', '../img/opciones/carillaestetica.png', '../img/imgDientes/00.png'),
(10, '../img/opciones/endodonciaRealizadaCentro.png', '../img/opciones/endodonciaRealizadaDerecha.png', '../img/opciones/endodonciaRealizadaAbajo.png', '../img/opciones/endodonciaRealizadaIzquierda.png', '../img/opciones/endodonciaRealizadaArriba.png', '../img/opciones/restauraciontemporal3.png', '../img/opciones/restauraciontemporal5.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(9, '../img/opciones/endodonciaIndicadaCentro.png', '../img/opciones/endodonciaIndicadaDerecha.png', '../img/opciones/endodonciaIndicadaAbajo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(6, '../img/opciones/erosionAbajo.png', '../img/opciones/erosionArriba.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/opciones/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(12, '../img/opciones/provisionalEnBuenEstadoCentro.png', '../img/opciones/provisionalEnBuenEstadoDerecha.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(11, '../img/opciones/provisionalEnMalEstadoCentro.png', '../img/opciones/provisionalEnMalEstadoDerecha.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(3, '../img/opciones/exodonciaCentro.png', '../img/opciones/exodonciaDerecha.png', '../img/opciones/exodonciaInferior.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(19, '../img/opciones/tratamientopulparuno.png', '../img/opciones/tratamientopulpardos.png', '../img/opciones/tratamientopulpartres.png', '../img/opciones/tratamientopular2.png', '../img/opciones/tratamientopular3.png', '../img/opciones/tratamientopular4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(20, '../img/opciones/piezandentariaenerupcion1.png', '../img/opciones/piezandentariaenerupcion.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(21, '../img/opciones/giroversion1.png', '../img/opciones/giroversion2.png', '../img/opciones/giroversion3.png', '../img/opciones/giroversion4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(23, '../img/opciones/coronaEnmalEstado.png', '../img/opciones/coronatemporal.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(24, '../img/opciones/coronaEnBuenEstado.png', '../img/opciones/coronametalica.png', '../img/opciones/coronafenestrada.png', '../img/opciones/coronametalceramica.png', '../img/opciones/coronaveneer.png', '../img/opciones/coronajacket.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(22, '../img/opciones/transposicion2.png', '../img/opciones/transposicion1.png', '../img/opciones/transposicion4.png', '../img/opciones/transposicion3.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(25, '../img/opciones/defectosdedesarrollodeesmalte1.png', '../img/opciones/defectosdedesarrollodeesmalte2.png', '../img/opciones/defectosdedesarrollodeesmalte3.png', '../img/opciones/defectosdedesarrollodeesmalte4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(26, '../img/opciones/posiciondentaria1.png', '../img/opciones/posiciondentaria2.png', '../img/opciones/posiciondentaria3.png', '../img/opciones/posiciondentaria4.png', '../img/opciones/posiciondentaria5.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(27, '../img/opciones/MP1.png', '../img/opciones/MP2.png', '../img/opciones/MP3.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(28, '../img/opciones/migracion1.png', '../img/opciones/migracion2.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tbl_simbologiafinal`
--

CREATE TABLE `tbl_simbologiafinal` (
  `idRegistroImg` int(11) NOT NULL,
  `imagen1` varchar(100) DEFAULT NULL,
  `imagen2` varchar(100) DEFAULT NULL,
  `imagen3` varchar(100) DEFAULT NULL,
  `imagen4` varchar(100) DEFAULT NULL,
  `imagen5` varchar(100) DEFAULT NULL,
  `imagen6` varchar(100) DEFAULT NULL,
  `imagen7` varchar(100) DEFAULT NULL,
  `imagen8` varchar(100) DEFAULT NULL,
  `imagen9` varchar(100) DEFAULT NULL,
  `imagen10` varchar(100) DEFAULT NULL,
  `imagen11` varchar(100) DEFAULT NULL,
  `imagen12` varchar(100) DEFAULT NULL,
  `imagen13` varchar(100) DEFAULT NULL,
  `imagen14` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

--
-- Volcado de datos para la tabla `tbl_simbologiafinal`
--

INSERT INTO `tbl_simbologiafinal` (`idRegistroImg`, `imagen1`, `imagen2`, `imagen3`, `imagen4`, `imagen5`, `imagen6`, `imagen7`, `imagen8`, `imagen9`, `imagen10`, `imagen11`, `imagen12`, `imagen13`, `imagen14`) VALUES
(1, '../img/opciones/cariadoCentro.png', '../img/opciones/cariadoDerecha.png', '../img/opciones/cariadoInferior.png', '../img/opciones/cariadoIzquierda.png', '../img/opciones/cariadoSuperior.png', '../img/opciones/cariesmanchablanca.png', '../img/opciones/cariesdentalesmalte.png', '../img/opciones/cariesdentaldentina.png', '../img/opciones/cariescompromisodepulpa.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(8, '../img/opciones/sellantePresenteCentro.png', '../img/opciones/sellantePresenteDerecho.png', '../img/opciones/sellantePresenteAbajo.png', '../img/opciones/sellantePresenteizquierda.png', '../img/opciones/sellantePresenteArriba.png', '../img/opciones/sellante.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(7, '../img/opciones/sellanteIndicaCentro.png', '../img/opciones/sellanteIndicadoAbajo.png', '../img/opciones/sellanteIndicadoArriba.png', '../img/opciones/sellanteIndicadoDerecha.png', '../img/opciones/sellanteIndicadoIzquierda.png', '../img/opciones/sellanterojo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(5, '../img/opciones/sinErupCentro.png', '../img/opciones/sinErupDerecha.png', '../img/opciones/sinErupAbajo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(4, '../img/opciones/exodonciaSimpleCentro.png', '../img/opciones/exodonciaSimpleDerecha.png', '../img/opciones/exodonciaSimpleAbajo.png', '../img/opciones/exodonciaSimpleIzquierda.png', '../img/opciones/exodonciaSimpleArriba.png', '../img/opciones/restauraciondefinitiva4.png', '../img/opciones/restauraciondefinitiva3.png', '../img/opciones/amalgamadental.png', '../img/opciones/resina.png', '../img/opciones/ionometrodevidrio.png', '../img/opciones/incrustacionmetalica.png', '../img/opciones/incrustacionestetica.png', '../img/opciones/carillaestetica.png', '../img/imgDientes/00.png'),
(10, '../img/opciones/endodonciaRealizadaCentro.png', '../img/opciones/endodonciaRealizadaDerecha.png', '../img/opciones/endodonciaRealizadaAbajo.png', '../img/opciones/endodonciaRealizadaIzquierda.png', '../img/opciones/endodonciaRealizadaArriba.png', '../img/opciones/restauraciontemporal3.png', '../img/opciones/restauraciontemporal5.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(9, '../img/opciones/endodonciaIndicadaCentro.png', '../img/opciones/endodonciaIndicadaDerecha.png', '../img/opciones/endodonciaIndicadaAbajo.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(6, '../img/opciones/erosionAbajo.png', '../img/opciones/erosionArriba.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/opciones/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(12, '../img/opciones/provisionalEnBuenEstadoCentro.png', '../img/opciones/provisionalEnBuenEstadoDerecha.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(11, '../img/opciones/provisionalEnMalEstadoCentro.png', '../img/opciones/provisionalEnMalEstadoDerecha.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(3, '../img/opciones/exodonciaCentro.png', '../img/opciones/exodonciaDerecha.png', '../img/opciones/exodonciaInferior.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(19, '../img/opciones/tratamientopulparuno.png', '../img/opciones/tratamientopulpardos.png', '../img/opciones/tratamientopulpartres.png', '../img/opciones/tratamientopular2.png', '../img/opciones/tratamientopular3.png', '../img/opciones/tratamientopular4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(20, '../img/opciones/piezandentariaenerupcion1.png', '../img/opciones/piezandentariaenerupcion.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(21, '../img/opciones/giroversion1.png', '../img/opciones/giroversion2.png', '../img/opciones/giroversion3.png', '../img/opciones/giroversion4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(23, '../img/opciones/coronaEnmalEstado.png', '../img/opciones/coronatemporal.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(24, '../img/opciones/coronaEnBuenEstado.png', '../img/opciones/coronametalica.png', '../img/opciones/coronafenestrada.png', '../img/opciones/coronametalceramica.png', '../img/opciones/coronaveneer.png', '../img/opciones/coronajacket.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(22, '../img/opciones/transposicion2.png', '../img/opciones/transposicion1.png', '../img/opciones/transposicion4.png', '../img/opciones/transposicion3.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(25, '../img/opciones/defectosdedesarrollodeesmalte1.png', '../img/opciones/defectosdedesarrollodeesmalte2.png', '../img/opciones/defectosdedesarrollodeesmalte3.png', '../img/opciones/defectosdedesarrollodeesmalte4.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(26, '../img/opciones/posiciondentaria1.png', '../img/opciones/posiciondentaria2.png', '../img/opciones/posiciondentaria3.png', '../img/opciones/posiciondentaria4.png', '../img/opciones/posiciondentaria5.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(27, '../img/opciones/MP1.png', '../img/opciones/MP2.png', '../img/opciones/MP3.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png'),
(28, '../img/opciones/migracion1.png', '../img/opciones/migracion2.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png', '../img/imgDientes/00.png');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tipo_usuario`
--

CREATE TABLE `tipo_usuario` (
  `id_tipo_usuario` int(11) NOT NULL,
  `nombre_tipo_usu` varchar(45) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tipo_usuario`
--

INSERT INTO `tipo_usuario` (`id_tipo_usuario`, `nombre_tipo_usu`) VALUES
(1, 'Administrador'),
(2, 'Doctor');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `tratamiento`
--

CREATE TABLE `tratamiento` (
  `tratamiento_id` int(11) NOT NULL,
  `nombre_trata` varchar(255) NOT NULL,
  `descripcion_trata` text NOT NULL,
  `tarifa_trata` decimal(10,2) NOT NULL,
  `especialidad_id` int(11) NOT NULL,
  `estado_trata` enum('ACTIVO','INACTIVO') DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `tratamiento`
--

INSERT INTO `tratamiento` (`tratamiento_id`, `nombre_trata`, `descripcion_trata`, `tarifa_trata`, `especialidad_id`, `estado_trata`) VALUES
(2, 'Destartaje', 'Destartaje oral en niños y adultos', '150.00', 14, 'ACTIVO'),
(3, 'Fluorización', 'fluorizacion oral', '200.00', 14, 'ACTIVO'),
(4, 'Fisioterapia Oral', 'Fisioterapia oral(Profilaxis)', '300.00', 14, 'ACTIVO'),
(5, 'Radiografía', 'Radiografía oral', '120.00', 14, 'ACTIVO'),
(6, 'Sellante', 'sellante oral', '220.00', 2, 'ACTIVO'),
(7, 'Resina simple', 'Uso de resina simple para sella hueco dental', '150.00', 2, 'ACTIVO'),
(8, 'Resina compuesta', 'resina compuesta para endodoncia', '120.00', 15, 'ACTIVO'),
(9, 'Exodoncia simple', 'exodoncia simple.', '200.00', 16, 'ACTIVO'),
(10, 'Corona', 'corona para diente molar', '22.00', 1, 'ACTIVO'),
(11, 'Modelos de Estudio', 'modelos de estudio', '345.00', 15, 'ACTIVO'),
(18, 'Ortodoncia fija', 'ortodoncia fija', '200.00', 15, 'ACTIVO'),
(19, 'Endodoncia', 'Endodoncia simple', '200.00', 3, 'ACTIVO');

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `usuario`
--

CREATE TABLE `usuario` (
  `usuario_id` int(11) NOT NULL,
  `usuario_usu` varchar(30) NOT NULL,
  `contrasena_usu` varchar(100) NOT NULL,
  `correo_usu` varchar(30) DEFAULT NULL,
  `sexo_usu` varchar(10) DEFAULT NULL,
  `id_tipo_usu` int(11) NOT NULL,
  `usu_status` enum('ACTIVO','INACTIVO') NOT NULL,
  `usu_intento` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Volcado de datos para la tabla `usuario`
--

INSERT INTO `usuario` (`usuario_id`, `usuario_usu`, `contrasena_usu`, `correo_usu`, `sexo_usu`, `id_tipo_usu`, `usu_status`, `usu_intento`) VALUES
(1, 'jersson123', '$2y$10$rbjOLevJQVURQEnrdznsReUoiWi704UXZvKSmFsSyit2RMr/o0a36', 'jerry_14_07@hotmail.com', 'Masculino', 1, 'ACTIVO', 0),
(34, 'yessica2021', '$2y$10$ARsS2ZHr6USY1WwguCjFPutmR2PryrGInLhZsc7v6D1fQLwqDbt0K', 'scyessica@gmail.com', 'Femenino', 2, 'ACTIVO', 0),
(35, 'jerry_14_07', '$2y$10$NlXypGI6YUWCNGE/V4xZyutlW/VAtPhQsYytKE.f6BVN3LygClzCa', 'jorge_14_07@outlook.com', 'Masculino', 1, 'INACTIVO', 2);

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `citas`
--
ALTER TABLE `citas`
  ADD PRIMARY KEY (`cita_id`),
  ADD KEY `id_paciente` (`id_paciente`),
  ADD KEY `medico_id` (`medico_id`);

--
-- Indices de la tabla `consulta`
--
ALTER TABLE `consulta`
  ADD PRIMARY KEY (`consulta_id`),
  ADD KEY `cita_id` (`cita_id`);

--
-- Indices de la tabla `controles`
--
ALTER TABLE `controles`
  ADD PRIMARY KEY (`controles_id`),
  ADD KEY `fk_fua_controles` (`fua_id`);

--
-- Indices de la tabla `detalle_ingreso_gastos`
--
ALTER TABLE `detalle_ingreso_gastos`
  ADD KEY `id_gastos` (`id_gastos`,`id_ingresos`),
  ADD KEY `id_ingresos` (`id_ingresos`);

--
-- Indices de la tabla `detalle_tratamiento`
--
ALTER TABLE `detalle_tratamiento`
  ADD PRIMARY KEY (`id_detalle_tratamiento`),
  ADD KEY `fua_id` (`fua_id`,`id_tratamiento`),
  ADD KEY `detalle_tratamiento_ibfk_1` (`id_tratamiento`);

--
-- Indices de la tabla `fua`
--
ALTER TABLE `fua`
  ADD PRIMARY KEY (`id_fua`),
  ADD KEY `id_consulta` (`id_consulta`,`id_historia`),
  ADD KEY `id_historia` (`id_historia`);

--
-- Indices de la tabla `gasto`
--
ALTER TABLE `gasto`
  ADD PRIMARY KEY (`id_gasto`);

--
-- Indices de la tabla `historia`
--
ALTER TABLE `historia`
  ADD PRIMARY KEY (`historia_id`),
  ADD KEY `id_paciente` (`id_paciente`);

--
-- Indices de la tabla `medico`
--
ALTER TABLE `medico`
  ADD PRIMARY KEY (`medico_id`),
  ADD KEY `id_usuario` (`id_usuario`);

--
-- Indices de la tabla `pacientes`
--
ALTER TABLE `pacientes`
  ADD PRIMARY KEY (`paciente_id`);

--
-- Indices de la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD PRIMARY KEY (`id_pago`),
  ADD KEY `id_precio_pactado` (`precio_pactado_id`);

--
-- Indices de la tabla `precio_pactado`
--
ALTER TABLE `precio_pactado`
  ADD PRIMARY KEY (`id_precio_pactado`),
  ADD KEY `id_paciente` (`id_paciente`),
  ADD KEY `id_paciente_2` (`id_paciente`);

--
-- Indices de la tabla `servicios`
--
ALTER TABLE `servicios`
  ADD PRIMARY KEY (`servicio_id`);

--
-- Indices de la tabla `tbl_imagendientefinal`
--
ALTER TABLE `tbl_imagendientefinal`
  ADD KEY `consulta_id` (`consulta_id`);

--
-- Indices de la tabla `tbl_odontograma_paciente`
--
ALTER TABLE `tbl_odontograma_paciente`
  ADD KEY `id_consulta` (`id_consulta`);

--
-- Indices de la tabla `tbl_odontograma_pacientefinal`
--
ALTER TABLE `tbl_odontograma_pacientefinal`
  ADD KEY `id_consulta` (`id_consulta`);

--
-- Indices de la tabla `tipo_usuario`
--
ALTER TABLE `tipo_usuario`
  ADD PRIMARY KEY (`id_tipo_usuario`);

--
-- Indices de la tabla `tratamiento`
--
ALTER TABLE `tratamiento`
  ADD PRIMARY KEY (`tratamiento_id`),
  ADD KEY `id_servicio` (`especialidad_id`);

--
-- Indices de la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`usuario_id`),
  ADD KEY `id_tipo_usu` (`id_tipo_usu`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `citas`
--
ALTER TABLE `citas`
  MODIFY `cita_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT de la tabla `consulta`
--
ALTER TABLE `consulta`
  MODIFY `consulta_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `controles`
--
ALTER TABLE `controles`
  MODIFY `controles_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de la tabla `detalle_tratamiento`
--
ALTER TABLE `detalle_tratamiento`
  MODIFY `id_detalle_tratamiento` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `fua`
--
ALTER TABLE `fua`
  MODIFY `id_fua` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT de la tabla `gasto`
--
ALTER TABLE `gasto`
  MODIFY `id_gasto` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=14;

--
-- AUTO_INCREMENT de la tabla `historia`
--
ALTER TABLE `historia`
  MODIFY `historia_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=56;

--
-- AUTO_INCREMENT de la tabla `medico`
--
ALTER TABLE `medico`
  MODIFY `medico_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de la tabla `pacientes`
--
ALTER TABLE `pacientes`
  MODIFY `paciente_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT de la tabla `pagos`
--
ALTER TABLE `pagos`
  MODIFY `id_pago` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT de la tabla `precio_pactado`
--
ALTER TABLE `precio_pactado`
  MODIFY `id_precio_pactado` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- AUTO_INCREMENT de la tabla `servicios`
--
ALTER TABLE `servicios`
  MODIFY `servicio_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=40;

--
-- AUTO_INCREMENT de la tabla `tipo_usuario`
--
ALTER TABLE `tipo_usuario`
  MODIFY `id_tipo_usuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de la tabla `tratamiento`
--
ALTER TABLE `tratamiento`
  MODIFY `tratamiento_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=20;

--
-- AUTO_INCREMENT de la tabla `usuario`
--
ALTER TABLE `usuario`
  MODIFY `usuario_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=36;

--
-- Restricciones para tablas volcadas
--

--
-- Filtros para la tabla `citas`
--
ALTER TABLE `citas`
  ADD CONSTRAINT `citas_ibfk_1` FOREIGN KEY (`id_paciente`) REFERENCES `pacientes` (`paciente_id`),
  ADD CONSTRAINT `citas_ibfk_2` FOREIGN KEY (`medico_id`) REFERENCES `medico` (`medico_id`);

--
-- Filtros para la tabla `consulta`
--
ALTER TABLE `consulta`
  ADD CONSTRAINT `consulta_ibfk_1` FOREIGN KEY (`cita_id`) REFERENCES `citas` (`cita_id`);

--
-- Filtros para la tabla `controles`
--
ALTER TABLE `controles`
  ADD CONSTRAINT `fk_fua_controles` FOREIGN KEY (`fua_id`) REFERENCES `fua` (`id_fua`);

--
-- Filtros para la tabla `detalle_ingreso_gastos`
--
ALTER TABLE `detalle_ingreso_gastos`
  ADD CONSTRAINT `detalle_ingreso_gastos_ibfk_1` FOREIGN KEY (`id_gastos`) REFERENCES `gasto` (`id_gasto`),
  ADD CONSTRAINT `detalle_ingreso_gastos_ibfk_2` FOREIGN KEY (`id_ingresos`) REFERENCES `pagos` (`id_pago`);

--
-- Filtros para la tabla `detalle_tratamiento`
--
ALTER TABLE `detalle_tratamiento`
  ADD CONSTRAINT `detalle_tratamiento_ibfk_1` FOREIGN KEY (`id_tratamiento`) REFERENCES `tratamiento` (`tratamiento_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `detalle_tratamiento_ibfk_2` FOREIGN KEY (`fua_id`) REFERENCES `fua` (`id_fua`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Filtros para la tabla `fua`
--
ALTER TABLE `fua`
  ADD CONSTRAINT `fua_ibfk_1` FOREIGN KEY (`id_historia`) REFERENCES `historia` (`historia_id`),
  ADD CONSTRAINT `fua_ibfk_2` FOREIGN KEY (`id_consulta`) REFERENCES `consulta` (`consulta_id`);

--
-- Filtros para la tabla `historia`
--
ALTER TABLE `historia`
  ADD CONSTRAINT `historia_ibfk_1` FOREIGN KEY (`id_paciente`) REFERENCES `pacientes` (`paciente_id`);

--
-- Filtros para la tabla `medico`
--
ALTER TABLE `medico`
  ADD CONSTRAINT `medico_ibfk_1` FOREIGN KEY (`id_usuario`) REFERENCES `usuario` (`usuario_id`);

--
-- Filtros para la tabla `pagos`
--
ALTER TABLE `pagos`
  ADD CONSTRAINT `pagos_ibfk_1` FOREIGN KEY (`precio_pactado_id`) REFERENCES `precio_pactado` (`id_precio_pactado`);

--
-- Filtros para la tabla `precio_pactado`
--
ALTER TABLE `precio_pactado`
  ADD CONSTRAINT `precio_pactado_ibfk_1` FOREIGN KEY (`id_paciente`) REFERENCES `pacientes` (`paciente_id`);

--
-- Filtros para la tabla `tbl_odontograma_paciente`
--
ALTER TABLE `tbl_odontograma_paciente`
  ADD CONSTRAINT `tbl_odontograma_paciente_ibfk_1` FOREIGN KEY (`id_consulta`) REFERENCES `consulta` (`consulta_id`);

--
-- Filtros para la tabla `tbl_odontograma_pacientefinal`
--
ALTER TABLE `tbl_odontograma_pacientefinal`
  ADD CONSTRAINT `tbl_odontograma_pacientefinal_ibfk_1` FOREIGN KEY (`id_consulta`) REFERENCES `consulta` (`consulta_id`);

--
-- Filtros para la tabla `tratamiento`
--
ALTER TABLE `tratamiento`
  ADD CONSTRAINT `tratamiento_ibfk_1` FOREIGN KEY (`especialidad_id`) REFERENCES `servicios` (`servicio_id`);

--
-- Filtros para la tabla `usuario`
--
ALTER TABLE `usuario`
  ADD CONSTRAINT `usuario_ibfk_1` FOREIGN KEY (`id_tipo_usu`) REFERENCES `tipo_usuario` (`id_tipo_usuario`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
