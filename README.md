# Sistema Odontologico

Sistema web para la gestion integral de una clinica odontologica. El proyecto centraliza pacientes, usuarios, doctores, citas, historias clinicas, consultas, odontogramas, tratamientos, pagos, ingresos, gastos y reportes administrativos en una aplicacion PHP orientada a entornos XAMPP/LAMP.

## Descripcion general

El Sistema Odontologico permite registrar y consultar la informacion operativa y clinica de un consultorio dental desde una interfaz administrativa. Su objetivo es reducir el manejo manual de fichas, mejorar el seguimiento del paciente y entregar informacion financiera y asistencial de forma mas ordenada.

La solucion esta organizada bajo una estructura por capas:

- `modelo/`: acceso a datos, consultas y reglas de persistencia.
- `controlador/`: procesamiento de solicitudes y coordinacion de acciones.
- `vista/`: pantallas principales del sistema.
- `ajax/`: operaciones asincronas del odontograma y actualizaciones dinamicas.
- `conexion_reporte/`: conexion utilizada por reportes.
- `Plantilla/`, `css/`, `js/`, `img/`, `src/`: recursos visuales, librerias, estilos y assets.
- `modelo/model_example.php`: plantilla segura de conexion sin credenciales reales.

## Arquitectura del sistema

El sistema sigue una arquitectura por capas (cliente-servidor, 3 capas) sobre PHP nativo, sin framework MVC formal pero con separacion logica entre vista, controlador y modelo.

```mermaid
flowchart TB
    subgraph Cliente["Capa de Presentacion (Cliente)"]
        A[Navegador Web]
    end

    subgraph Vista["Capa Vista"]
        B[vista/]
        B1[Plantilla/ - AdminLTE/Bootstrap]
        C[ajax/ - Operaciones asincronas]
    end

    subgraph Controlador["Capa Controlador"]
        D[controlador/]
        D1[PHPMailer]
    end

    subgraph Modelo["Capa Modelo / Datos"]
        E[modelo/]
        E1[conexion_reporte/]
    end

    subgraph Reportes["Generacion de Reportes"]
        F[vista/libreporte/]
        F1[mPDF / FPDI]
    end

    subgraph BD["Base de Datos"]
        G[(MySQL/MariaDB<br/>bd_hc_odontologia)]
    end

    A -->|HTTP Request| B
    B --> B1
    A -->|AJAX/JSON| C
    B -->|Llama a| D
    C -->|Llama a| D
    D --> D1
    D -->|Consultas/Persistencia| E
    E -->|mysqli/PDO| G
    D -->|Solicita reporte| F
    F --> F1
    F1 --> E1
    E1 -->|Lectura de datos| G
    D -->|Respuesta HTML/JSON| A
```

**Flujo general:**

1. El navegador solicita una pantalla (`vista/`) o dispara una accion AJAX (`ajax/`).
2. La solicitud es procesada por el `controlador/` correspondiente, que aplica la logica de negocio.
3. El controlador invoca al `modelo/` para leer o persistir datos en MySQL/MariaDB.
4. Para reportes, el flujo usa `conexion_reporte/` junto con mPDF/FPDI para generar PDFs, boletas, vouchers y comprobantes.
5. El controlador devuelve la respuesta (HTML renderizado o JSON) hacia la vista o el cliente AJAX.

## Modulos principales

- Gestion de pacientes: registro, edicion, busqueda, listado y control de estado.
- Gestion de doctores: administracion de informacion profesional y vinculacion con usuarios.
- Gestion de usuarios: autenticacion, roles, estados, intentos de acceso y recuperacion de credenciales.
- Citas odontologicas: programacion, control de atencion, medico asignado y paciente relacionado.
- Consultas: registro de diagnostico presuntivo, diagnostico definitivo, descripcion y estado de atencion.
- Historia clinica: antecedentes, datos generales, signos, sintomas, evaluacion y seguimiento.
- Odontograma: manejo grafico de piezas dentales, simbologia, diagnostico inicial y diagnostico final.
- Tratamientos y especialidades: catalogo de procedimientos, tarifas y relacion con especialidades.
- Pagos e ingresos: control de montos pactados, saldos, pagos realizados e ingresos por fechas.
- Gastos: registro y consulta de egresos operativos.
- Reportes: generacion de comprobantes, boletas, vouchers, tickets y documentos clinicos/administrativos.
- Graficos: visualizacion de indicadores administrativos para apoyo a la toma de decisiones.

## Tecnologias utilizadas

- PHP 7.x/8.x
- MySQL/MariaDB
- Apache mediante XAMPP
- HTML5, CSS3 y JavaScript
- jQuery y AJAX
- Bootstrap/AdminLTE
- DataTables
- Select2
- SweetAlert2
- PHPMailer
- mPDF/FPDI para reportes PDF

## Requisitos

- XAMPP, WAMP, Laragon o entorno LAMP equivalente.
- PHP con extensiones `mysqli` y `pdo_mysql` habilitadas.
- MySQL o MariaDB.
- Navegador web moderno.

## Instalacion local

1. Clonar o copiar el proyecto en el directorio web local:

   ```bash
   C:\xampp\htdocs\SISTEMAODONTOLOGICO
   ```

2. Iniciar Apache y MySQL desde el panel de XAMPP.

3. Crear una base de datos llamada:

   ```sql
   bd_hc_odontologia
   ```

4. Importar el script de base de datos entregado por separado:

   ```bash
   bd_hc_odontologia.sql
   ```

5. Verificar las credenciales de conexion en los archivos reales del proyecto o tomar como referencia:

   ```bash
   modelo/model_example.php
   ```

6. Acceder desde el navegador:

   ```text
   http://localhost/SISTEMAODONTOLOGICO/
   ```

## Configuracion de base de datos

El proyecto original utiliza la base de datos `bd_hc_odontologia` en `localhost`. Para evitar exponer credenciales reales en el repositorio, los archivos reales de conexion deben mantenerse fuera de GitHub y se incluye `modelo/model_example.php` como plantilla profesional de conexion.

Variables sugeridas:

```env
DB_HOST=localhost
DB_NAME=bd_hc_odontologia
DB_USER=root
DB_PASS=
DB_CHARSET=utf8mb4
```

En entornos productivos se recomienda:

- Crear un usuario MySQL exclusivo para la aplicacion.
- Evitar el usuario `root`.
- Usar contrasenas robustas.
- Restringir permisos de base de datos al minimo necesario.
- No versionar archivos con credenciales reales.
- No subir `modelo/modelo_conexion.php`, `modelo/conexiondbodontograma.php`, `modelo/conexiondbodontogramafinal.php`, `modelo/nuevaConexion.php`, `modelo/nuevaConexionfinal.php` ni `conexion_reporte/r_conexion.php` si contienen credenciales locales o productivas.

## Modelo de datos

La base de datos incluye tablas y procedimientos relacionados con:

- Pacientes.
- Usuarios y tipos de usuario.
- Medicos/doctores.
- Citas.
- Consultas.
- Historias clinicas.
- FUA y controles.
- Tratamientos.
- Especialidades/servicios.
- Pagos y precios pactados.
- Gastos e ingresos.
- Odontogramas, imagenes dentales, monitores y simbologia.

## Indicadores de mejora esperados

Estas metricas son estimaciones funcionales basadas en la digitalizacion del flujo odontologico frente a una gestion manual o dispersa. Deben validarse con datos reales de uso en produccion.

| Area | Mejora esperada | Impacto |
| --- | ---: | --- |
| Registro de pacientes | 60% menos tiempo | Formularios centralizados y busqueda rapida de informacion. |
| Consulta de historia clinica | 70% mas rapidez | Acceso digital a antecedentes, diagnosticos y controles. |
| Seguimiento de tratamientos | 55% mejor trazabilidad | Relacion entre consultas, FUA, tratamientos y pagos. |
| Control de citas | 50% menos desorden operativo | Programacion con medico, paciente, hora, fecha y estado. |
| Gestion de pagos | 65% mas control financiero | Saldos, montos pactados y pagos registrados por paciente. |
| Reportes administrativos | 75% menos elaboracion manual | Generacion de documentos y comprobantes desde el sistema. |
| Busqueda de informacion | 80% menos dependencia de archivos fisicos | Datos clinicos y administrativos disponibles desde la plataforma. |
| Control de usuarios | 45% mas seguridad operativa | Roles, estados, intentos de acceso y autenticacion. |

## Beneficios del sistema

- Centraliza informacion clinica, administrativa y financiera.
- Reduce duplicidad de registros.
- Facilita la trazabilidad del tratamiento odontologico.
- Mejora el control de saldos y pagos.
- Acelera la atencion al paciente.
- Permite consultar historiales y odontogramas desde un mismo entorno.
- Ordena los procesos internos de una clinica o consultorio dental.

## Seguridad y buenas practicas

- Mantener credenciales fuera del codigo fuente.
- Usar `password_hash` y `password_verify` para contrasenas.
- Validar entradas del usuario en formularios y controladores.
- Usar consultas preparadas en nuevas funcionalidades.
- Restringir accesos por rol.
- Realizar copias de seguridad periodicas de la base de datos.
- Revisar permisos de archivos en servidores productivos.
- Mantener actualizadas las librerias externas.

## Estructura recomendada para repositorio

```text
SISTEMAODONTOLOGICO/
├── ajax/
├── conexion_reporte/
├── controlador/
├── css/
├── img/
├── js/
├── Login/
├── modelo/
│   └── model_example.php
├── Plantilla/
├── src/
├── vista/
├── .gitignore
└── README.md
```

## Versionamiento de archivos SQL

Los archivos `.sql` no deben subirse al repositorio porque pueden contener estructura sensible, datos de pacientes, usuarios, procedimientos, credenciales historicas o informacion operativa de la clinica. El archivo `.gitignore` excluye dumps y scripts de base de datos para proteger la informacion.

Para instalar el sistema, el script `bd_hc_odontologia.sql` debe manejarse como recurso privado y entregarse por un canal seguro cuando sea necesario.

## Estado del proyecto

Proyecto orientado a implementacion academica, demostrativa o base de desarrollo para una solucion odontologica. Puede ser extendido con:

- Panel de auditoria.
- API REST.
- Historial de cambios por usuario.
- Migraciones de base de datos.
- Pruebas automatizadas.
- Configuracion por variables de entorno.
- Mejoras de seguridad en consultas heredadas.

## Autor

Desarrollado por **Jersson Corilla**.

## Derechos de autor

Copyright (c) 2026 Jersson Corilla. Todos los derechos reservados.

Este software, su codigo fuente, estructura, documentacion, recursos y base de datos pertenecen a su autor. Queda prohibida la copia, distribucion, modificacion, publicacion, sublicenciamiento, venta o uso comercial no autorizado sin permiso previo y por escrito del titular de los derechos.

El uso de librerias de terceros se mantiene sujeto a las licencias propias de cada dependencia incluida en el proyecto.

## Licencia

Uso privado y academico autorizado por el titular del repositorio. Para uso comercial, redistribucion o publicacion derivada, solicitar autorizacion expresa al autor.
