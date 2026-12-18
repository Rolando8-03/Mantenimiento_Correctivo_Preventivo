/*
    UNIVERSIDAD AMERICANA 
    Facultad de Ingeniería y Arquitectura

    Sistema de Gestión de Mantenimiento Preventivo y Correctivo
    Script de SQL Server

    Integrantes: 
    Rolando Enrique Mayorga Mena
    Alex Josué Fonseca Velásquez,
    Mauro Engelbert Delgado Saenz
    Dylan Andrés Mora Castillo

    Asignatura:
    CNU0325 - Base de Datos I - Grupo 4

    Docente: 
    MSc. Armando José López López
*/

USE master;
GO
SET NOCOUNT ON;
GO

PRINT N'Preparando carpeta física para la base de datos...';
GO

DECLARE @RutaBase NVARCHAR(260) = N'C:\BD_MantenimientoPreventivoCorrectivo';
DECLARE @Comando NVARCHAR(4000) = N'IF NOT EXIST "' + @RutaBase + N'" MKDIR "' + @RutaBase + N'"';
DECLARE @ShowAdvancedOriginal INT;
DECLARE @XpCmdShellOriginal INT;

SELECT @ShowAdvancedOriginal = CAST(value_in_use AS INT)
FROM sys.configurations
WHERE name = 'show advanced options';

SELECT @XpCmdShellOriginal = CAST(value_in_use AS INT)
FROM sys.configurations
WHERE name = 'xp_cmdshell';

IF @ShowAdvancedOriginal = 0
BEGIN
    EXEC sp_configure 'show advanced options', 1;
    RECONFIGURE;
END;

IF @XpCmdShellOriginal = 0
BEGIN
    EXEC sp_configure 'xp_cmdshell', 1;
    RECONFIGURE;
END;

EXEC xp_cmdshell @Comando, NO_OUTPUT;

IF @XpCmdShellOriginal = 0
BEGIN
    EXEC sp_configure 'xp_cmdshell', 0;
    RECONFIGURE;
END;

IF @ShowAdvancedOriginal = 0
BEGIN
    EXEC sp_configure 'show advanced options', 0;
    RECONFIGURE;
END;
GO

PRINT N'Creando base de datos si no existe...';
GO

IF DB_ID(N'BD_MantenimientoPreventivoCorrectivo') IS NULL
BEGIN
    CREATE DATABASE BD_MantenimientoPreventivoCorrectivo
    ON PRIMARY
    (
        NAME = N'BD_MantenimientoPreventivoCorrectivo_Data',
        FILENAME = N'C:\BD_MantenimientoPreventivoCorrectivo\BD_MantenimientoPreventivoCorrectivo.mdf',
        SIZE = 64MB,
        MAXSIZE = 1024MB,
        FILEGROWTH = 32MB
    )
    LOG ON
    (
        NAME = N'BD_MantenimientoPreventivoCorrectivo_Log',
        FILENAME = N'C:\BD_MantenimientoPreventivoCorrectivo\BD_MantenimientoPreventivoCorrectivo.ldf',
        SIZE = 32MB,
        MAXSIZE = 512MB,
        FILEGROWTH = 16MB
    );
END;
GO

ALTER DATABASE BD_MantenimientoPreventivoCorrectivo SET RECOVERY SIMPLE;
GO

USE BD_MantenimientoPreventivoCorrectivo;
GO
SET NOCOUNT ON;
GO

PRINT N'Creando tablas base y catálogos...';
GO

IF OBJECT_ID(N'dbo.Rol', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Rol
    (
        idRol INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rol PRIMARY KEY,
        nombreRol NVARCHAR(50) NOT NULL,
        descripcion NVARCHAR(200) NULL,
        nivelAcceso INT NOT NULL,
        estadoRol NVARCHAR(20) NOT NULL CONSTRAINT DF_Rol_EstadoRol DEFAULT(N'Activo'),
        CONSTRAINT UQ_Rol_NombreRol UNIQUE(nombreRol),
        CONSTRAINT CK_Rol_NivelAcceso CHECK(nivelAcceso BETWEEN 1 AND 5),
        CONSTRAINT CK_Rol_EstadoRol CHECK(estadoRol IN (N'Activo', N'Inactivo'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Usuario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Usuario
    (
        idUsuario INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Usuario PRIMARY KEY,
        nombreUsuario NVARCHAR(50) NOT NULL,
        contrasenaHash NVARCHAR(255) NOT NULL,
        nombres NVARCHAR(80) NOT NULL,
        apellidos NVARCHAR(80) NOT NULL,
        correo NVARCHAR(100) NULL,
        idRol INT NOT NULL,
        estadoUsuario NVARCHAR(20) NOT NULL CONSTRAINT DF_Usuario_EstadoUsuario DEFAULT(N'Activo'),
        fechaCreacion DATE NOT NULL CONSTRAINT DF_Usuario_FechaCreacion DEFAULT(CONVERT(DATE, GETDATE())),
        CONSTRAINT UQ_Usuario_NombreUsuario UNIQUE(nombreUsuario),
        CONSTRAINT CK_Usuario_EstadoUsuario CHECK(estadoUsuario IN (N'Activo', N'Inactivo', N'Bloqueado')),
        CONSTRAINT FK_Usuario_Rol FOREIGN KEY(idRol) REFERENCES dbo.Rol(idRol) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.Ubicacion', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Ubicacion
    (
        idUbicacion INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Ubicacion PRIMARY KEY,
        nombreUbicacion NVARCHAR(80) NOT NULL,
        tipoUbicacion NVARCHAR(40) NOT NULL,
        direccionDetalle NVARCHAR(200) NULL,
        estadoUbicacion NVARCHAR(20) NOT NULL CONSTRAINT DF_Ubicacion_EstadoUbicacion DEFAULT(N'Activa'),
        CONSTRAINT UQ_Ubicacion_NombreUbicacion UNIQUE(nombreUbicacion),
        CONSTRAINT CK_Ubicacion_TipoUbicacion CHECK(tipoUbicacion IN (N'Bodega', N'Taller', N'Planta', N'Oficina', N'Patio', N'Otro')),
        CONSTRAINT CK_Ubicacion_EstadoUbicacion CHECK(estadoUbicacion IN (N'Activa', N'Inactiva'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Proveedor', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Proveedor
    (
        idProveedor INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Proveedor PRIMARY KEY,
        nombreProveedor NVARCHAR(120) NOT NULL,
        ruc NVARCHAR(20) NULL,
        telefono NVARCHAR(20) NULL,
        correo NVARCHAR(100) NULL,
        direccion NVARCHAR(200) NULL,
        tipoProveedor NVARCHAR(50) NOT NULL,
        estadoProveedor NVARCHAR(20) NOT NULL CONSTRAINT DF_Proveedor_EstadoProveedor DEFAULT(N'Activo'),
        CONSTRAINT CK_Proveedor_TipoProveedor CHECK(tipoProveedor IN (N'Activos', N'Repuestos', N'Servicios', N'Garantía', N'Mixto')),
        CONSTRAINT CK_Proveedor_EstadoProveedor CHECK(estadoProveedor IN (N'Activo', N'Inactivo'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Tecnico', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tecnico
    (
        idTecnico INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Tecnico PRIMARY KEY,
        codigoTecnico NVARCHAR(20) NOT NULL,
        idUsuario INT NULL,
        nombres NVARCHAR(80) NOT NULL,
        apellidos NVARCHAR(80) NOT NULL,
        especialidad NVARCHAR(80) NOT NULL,
        telefono NVARCHAR(20) NULL,
        correo NVARCHAR(100) NULL,
        tarifaHora DECIMAL(10,2) NOT NULL,
        estadoTecnico NVARCHAR(30) NOT NULL CONSTRAINT DF_Tecnico_EstadoTecnico DEFAULT(N'Disponible'),
        fechaContratacion DATE NULL,
        CONSTRAINT UQ_Tecnico_CodigoTecnico UNIQUE(codigoTecnico),
        CONSTRAINT CK_Tecnico_Especialidad CHECK(especialidad IN (N'Mecánica', N'Eléctrica', N'Electrónica', N'Industrial', N'General')),
        CONSTRAINT CK_Tecnico_TarifaHora CHECK(tarifaHora >= 0),
        CONSTRAINT CK_Tecnico_EstadoTecnico CHECK(estadoTecnico IN (N'Disponible', N'Ocupado', N'Inactivo')),
        CONSTRAINT FK_Tecnico_Usuario FOREIGN KEY(idUsuario) REFERENCES dbo.Usuario(idUsuario) ON DELETE SET NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.Activo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Activo
    (
        idActivo INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Activo PRIMARY KEY,
        codigoActivo NVARCHAR(20) NOT NULL,
        nombreActivo NVARCHAR(100) NOT NULL,
        tipoActivo NVARCHAR(50) NOT NULL,
        marca NVARCHAR(50) NULL,
        modelo NVARCHAR(50) NULL,
        numeroSerie NVARCHAR(50) NULL,
        fechaAdquisicion DATE NULL,
        estadoActivo NVARCHAR(30) NOT NULL CONSTRAINT DF_Activo_EstadoActivo DEFAULT(N'Operativo'),
        criticidad NVARCHAR(20) NOT NULL,
        idUbicacion INT NOT NULL,
        idProveedor INT NULL,
        idUsuarioResponsable INT NULL,
        fechaRegistro DATE NOT NULL CONSTRAINT DF_Activo_FechaRegistro DEFAULT(CONVERT(DATE, GETDATE())),
        CONSTRAINT UQ_Activo_CodigoActivo UNIQUE(codigoActivo),
        CONSTRAINT CK_Activo_TipoActivo CHECK(tipoActivo IN (N'Máquina', N'Equipo', N'Herramienta', N'Vehículo', N'Infraestructura')),
        CONSTRAINT CK_Activo_EstadoActivo CHECK(estadoActivo IN (N'Operativo', N'En mantenimiento', N'Dañado', N'Inactivo', N'Dado de baja')),
        CONSTRAINT CK_Activo_Criticidad CHECK(criticidad IN (N'Baja', N'Media', N'Alta', N'Crítica')),
        CONSTRAINT FK_Activo_Ubicacion FOREIGN KEY(idUbicacion) REFERENCES dbo.Ubicacion(idUbicacion) ON DELETE NO ACTION,
        CONSTRAINT FK_Activo_Proveedor FOREIGN KEY(idProveedor) REFERENCES dbo.Proveedor(idProveedor) ON DELETE SET NULL,
        CONSTRAINT FK_Activo_UsuarioResponsable FOREIGN KEY(idUsuarioResponsable) REFERENCES dbo.Usuario(idUsuario) ON DELETE SET NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.Repuesto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Repuesto
    (
        idRepuesto INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Repuesto PRIMARY KEY,
        codigoRepuesto NVARCHAR(20) NOT NULL,
        nombreRepuesto NVARCHAR(100) NOT NULL,
        descripcion NVARCHAR(200) NULL,
        unidadMedida NVARCHAR(20) NOT NULL,
        stockActual INT NOT NULL,
        stockMinimo INT NOT NULL,
        costoUnitario DECIMAL(10,2) NOT NULL,
        idProveedor INT NULL,
        estadoRepuesto NVARCHAR(20) NOT NULL CONSTRAINT DF_Repuesto_EstadoRepuesto DEFAULT(N'Activo'),
        CONSTRAINT UQ_Repuesto_CodigoRepuesto UNIQUE(codigoRepuesto),
        CONSTRAINT CK_Repuesto_UnidadMedida CHECK(unidadMedida IN (N'Unidad', N'Caja', N'Metro', N'Litro', N'Kilogramo')),
        CONSTRAINT CK_Repuesto_StockActual CHECK(stockActual >= 0),
        CONSTRAINT CK_Repuesto_StockMinimo CHECK(stockMinimo >= 0),
        CONSTRAINT CK_Repuesto_CostoUnitario CHECK(costoUnitario >= 0),
        CONSTRAINT CK_Repuesto_EstadoRepuesto CHECK(estadoRepuesto IN (N'Activo', N'Inactivo')),
        CONSTRAINT FK_Repuesto_Proveedor FOREIGN KEY(idProveedor) REFERENCES dbo.Proveedor(idProveedor) ON DELETE SET NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.Herramienta', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Herramienta
    (
        idHerramienta INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Herramienta PRIMARY KEY,
        codigoHerramienta NVARCHAR(20) NOT NULL,
        nombreHerramienta NVARCHAR(100) NOT NULL,
        tipoHerramienta NVARCHAR(50) NOT NULL,
        estadoHerramienta NVARCHAR(30) NOT NULL CONSTRAINT DF_Herramienta_EstadoHerramienta DEFAULT(N'Disponible'),
        idUbicacion INT NOT NULL,
        fechaAdquisicion DATE NULL,
        CONSTRAINT UQ_Herramienta_CodigoHerramienta UNIQUE(codigoHerramienta),
        CONSTRAINT CK_Herramienta_TipoHerramienta CHECK(tipoHerramienta IN (N'Manual', N'Eléctrica', N'Medición', N'Seguridad', N'Especial')),
        CONSTRAINT CK_Herramienta_EstadoHerramienta CHECK(estadoHerramienta IN (N'Disponible', N'En uso', N'Dañada', N'Inactiva')),
        CONSTRAINT FK_Herramienta_Ubicacion FOREIGN KEY(idUbicacion) REFERENCES dbo.Ubicacion(idUbicacion) ON DELETE NO ACTION
    );
END;
GO

PRINT N'Creando tablas de mantenimiento...';
GO

IF OBJECT_ID(N'dbo.TipoMantenimiento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TipoMantenimiento
    (
        idTipoMantenimiento INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TipoMantenimiento PRIMARY KEY,
        nombreTipo NVARCHAR(30) NOT NULL,
        descripcion NVARCHAR(150) NULL,
        estadoTipo NVARCHAR(20) NOT NULL CONSTRAINT DF_TipoMantenimiento_EstadoTipo DEFAULT(N'Activo'),
        CONSTRAINT UQ_TipoMantenimiento_NombreTipo UNIQUE(nombreTipo),
        CONSTRAINT CK_TipoMantenimiento_EstadoTipo CHECK(estadoTipo IN (N'Activo', N'Inactivo'))
    );
END;
GO

IF OBJECT_ID(N'dbo.Prioridad', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Prioridad
    (
        idPrioridad INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Prioridad PRIMARY KEY,
        nombrePrioridad NVARCHAR(20) NOT NULL,
        tiempoRespuestaHoras INT NOT NULL,
        descripcion NVARCHAR(150) NULL,
        estadoPrioridad NVARCHAR(20) NOT NULL CONSTRAINT DF_Prioridad_EstadoPrioridad DEFAULT(N'Activo'),
        CONSTRAINT UQ_Prioridad_NombrePrioridad UNIQUE(nombrePrioridad),
        CONSTRAINT CK_Prioridad_TiempoRespuestaHoras CHECK(tiempoRespuestaHoras > 0),
        CONSTRAINT CK_Prioridad_EstadoPrioridad CHECK(estadoPrioridad IN (N'Activo', N'Inactivo'))
    );
END;
GO

IF OBJECT_ID(N'dbo.PlanMantenimiento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PlanMantenimiento
    (
        idPlan INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_PlanMantenimiento PRIMARY KEY,
        codigoPlan NVARCHAR(25) NOT NULL,
        idActivo INT NOT NULL,
        nombrePlan NVARCHAR(100) NOT NULL,
        descripcionPlan NVARCHAR(300) NULL,
        frecuenciaValor INT NOT NULL,
        unidadFrecuencia NVARCHAR(20) NOT NULL,
        fechaInicio DATE NOT NULL,
        fechaFin DATE NULL,
        proximaFechaProgramada DATE NOT NULL,
        ultimaFechaGenerada DATE NULL,
        estadoPlan NVARCHAR(20) NOT NULL CONSTRAINT DF_PlanMantenimiento_EstadoPlan DEFAULT(N'Activo'),
        idUsuarioCreador INT NOT NULL,
        CONSTRAINT UQ_PlanMantenimiento_CodigoPlan UNIQUE(codigoPlan),
        CONSTRAINT CK_PlanMantenimiento_FrecuenciaValor CHECK(frecuenciaValor > 0),
        CONSTRAINT CK_PlanMantenimiento_UnidadFrecuencia CHECK(unidadFrecuencia IN (N'Día', N'Semana', N'Mes', N'Año', N'Horas uso', N'Ciclos')),
        CONSTRAINT CK_PlanMantenimiento_Fechas CHECK(fechaFin IS NULL OR fechaFin >= fechaInicio),
        CONSTRAINT CK_PlanMantenimiento_EstadoPlan CHECK(estadoPlan IN (N'Activo', N'Suspendido', N'Finalizado')),
        CONSTRAINT FK_PlanMantenimiento_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE CASCADE,
        CONSTRAINT FK_PlanMantenimiento_UsuarioCreador FOREIGN KEY(idUsuarioCreador) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.TareaPreventiva', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.TareaPreventiva
    (
        idTarea INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_TareaPreventiva PRIMARY KEY,
        idPlan INT NOT NULL,
        nombreTarea NVARCHAR(100) NOT NULL,
        descripcionTarea NVARCHAR(300) NOT NULL,
        tiempoEstimadoHoras DECIMAL(6,2) NULL,
        ordenEjecucion INT NOT NULL,
        requiereParo BIT NOT NULL CONSTRAINT DF_TareaPreventiva_RequiereParo DEFAULT(0),
        estadoTarea NVARCHAR(20) NOT NULL CONSTRAINT DF_TareaPreventiva_EstadoTarea DEFAULT(N'Activa'),
        CONSTRAINT CK_TareaPreventiva_TiempoEstimado CHECK(tiempoEstimadoHoras IS NULL OR tiempoEstimadoHoras >= 0),
        CONSTRAINT CK_TareaPreventiva_OrdenEjecucion CHECK(ordenEjecucion > 0),
        CONSTRAINT CK_TareaPreventiva_EstadoTarea CHECK(estadoTarea IN (N'Activa', N'Inactiva')),
        CONSTRAINT FK_TareaPreventiva_PlanMantenimiento FOREIGN KEY(idPlan) REFERENCES dbo.PlanMantenimiento(idPlan) ON DELETE CASCADE
    );
END;
GO

IF OBJECT_ID(N'dbo.SolicitudMantenimiento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.SolicitudMantenimiento
    (
        idSolicitud INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_SolicitudMantenimiento PRIMARY KEY,
        codigoSolicitud NVARCHAR(25) NOT NULL,
        idActivo INT NOT NULL,
        idTipoMantenimiento INT NOT NULL,
        idPrioridad INT NOT NULL,
        fechaReporte DATETIME2 NOT NULL CONSTRAINT DF_SolicitudMantenimiento_FechaReporte DEFAULT(SYSDATETIME()),
        descripcionFalla NVARCHAR(300) NOT NULL,
        estadoSolicitud NVARCHAR(30) NOT NULL CONSTRAINT DF_SolicitudMantenimiento_EstadoSolicitud DEFAULT(N'Pendiente'),
        idUsuarioReporta INT NOT NULL,
        observaciones NVARCHAR(250) NULL,
        CONSTRAINT UQ_SolicitudMantenimiento_CodigoSolicitud UNIQUE(codigoSolicitud),
        CONSTRAINT CK_SolicitudMantenimiento_EstadoSolicitud CHECK(estadoSolicitud IN (N'Pendiente', N'Aprobada', N'Rechazada', N'Convertida en orden', N'Atendida')),
        CONSTRAINT FK_SolicitudMantenimiento_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE NO ACTION,
        CONSTRAINT FK_SolicitudMantenimiento_Tipo FOREIGN KEY(idTipoMantenimiento) REFERENCES dbo.TipoMantenimiento(idTipoMantenimiento) ON DELETE NO ACTION,
        CONSTRAINT FK_SolicitudMantenimiento_Prioridad FOREIGN KEY(idPrioridad) REFERENCES dbo.Prioridad(idPrioridad) ON DELETE NO ACTION,
        CONSTRAINT FK_SolicitudMantenimiento_UsuarioReporta FOREIGN KEY(idUsuarioReporta) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.OrdenTrabajo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrdenTrabajo
    (
        idOrden INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrdenTrabajo PRIMARY KEY,
        codigoOrden NVARCHAR(25) NOT NULL,
        idActivo INT NOT NULL,
        idSolicitud INT NULL,
        idPlan INT NULL,
        idTipoMantenimiento INT NOT NULL,
        idPrioridad INT NOT NULL,
        fechaCreacion DATETIME2 NOT NULL CONSTRAINT DF_OrdenTrabajo_FechaCreacion DEFAULT(SYSDATETIME()),
        fechaProgramada DATE NOT NULL,
        estadoOrden NVARCHAR(30) NOT NULL CONSTRAINT DF_OrdenTrabajo_EstadoOrden DEFAULT(N'Pendiente'),
        descripcionTrabajo NVARCHAR(300) NOT NULL,
        idUsuarioCreador INT NOT NULL,
        CONSTRAINT UQ_OrdenTrabajo_CodigoOrden UNIQUE(codigoOrden),
        CONSTRAINT CK_OrdenTrabajo_EstadoOrden CHECK(estadoOrden IN (N'Pendiente', N'Asignada', N'En proceso', N'Cerrada', N'Cancelada')),
        CONSTRAINT CK_OrdenTrabajo_Origen CHECK
        (
            (idSolicitud IS NOT NULL AND idPlan IS NULL)
            OR
            (idSolicitud IS NULL AND idPlan IS NOT NULL)
        ),
        CONSTRAINT FK_OrdenTrabajo_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE NO ACTION,
        CONSTRAINT FK_OrdenTrabajo_Solicitud FOREIGN KEY(idSolicitud) REFERENCES dbo.SolicitudMantenimiento(idSolicitud) ON DELETE SET NULL,
        CONSTRAINT FK_OrdenTrabajo_Plan FOREIGN KEY(idPlan) REFERENCES dbo.PlanMantenimiento(idPlan) ON DELETE SET NULL,
        CONSTRAINT FK_OrdenTrabajo_Tipo FOREIGN KEY(idTipoMantenimiento) REFERENCES dbo.TipoMantenimiento(idTipoMantenimiento) ON DELETE NO ACTION,
        CONSTRAINT FK_OrdenTrabajo_Prioridad FOREIGN KEY(idPrioridad) REFERENCES dbo.Prioridad(idPrioridad) ON DELETE NO ACTION,
        CONSTRAINT FK_OrdenTrabajo_UsuarioCreador FOREIGN KEY(idUsuarioCreador) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO

PRINT N'Creando tablas de ejecución, inventario, servicios y costos...';
GO

IF OBJECT_ID(N'dbo.AsignacionOrden', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.AsignacionOrden
    (
        idAsignacion INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_AsignacionOrden PRIMARY KEY,
        idOrden INT NOT NULL,
        idTecnico INT NOT NULL,
        fechaAsignacion DATETIME2 NOT NULL CONSTRAINT DF_AsignacionOrden_FechaAsignacion DEFAULT(SYSDATETIME()),
        rolEnOrden NVARCHAR(40) NOT NULL,
        estadoAsignacion NVARCHAR(30) NOT NULL CONSTRAINT DF_AsignacionOrden_EstadoAsignacion DEFAULT(N'Activa'),
        observaciones NVARCHAR(200) NULL,
        CONSTRAINT CK_AsignacionOrden_RolEnOrden CHECK(rolEnOrden IN (N'Responsable', N'Apoyo', N'Supervisor')),
        CONSTRAINT CK_AsignacionOrden_EstadoAsignacion CHECK(estadoAsignacion IN (N'Activa', N'Finalizada', N'Cancelada')),
        CONSTRAINT UQ_AsignacionOrden_TecnicoOrden UNIQUE(idOrden, idTecnico),
        CONSTRAINT FK_AsignacionOrden_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE CASCADE,
        CONSTRAINT FK_AsignacionOrden_Tecnico FOREIGN KEY(idTecnico) REFERENCES dbo.Tecnico(idTecnico) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.EjecucionOrden', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EjecucionOrden
    (
        idEjecucion INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_EjecucionOrden PRIMARY KEY,
        idOrden INT NOT NULL,
        fechaInicio DATETIME2 NOT NULL,
        fechaFin DATETIME2 NULL,
        diagnostico NVARCHAR(300) NOT NULL,
        trabajoRealizado NVARCHAR(400) NOT NULL,
        horasTrabajadas DECIMAL(6,2) NOT NULL,
        resultadoEjecucion NVARCHAR(40) NOT NULL,
        estadoFinalActivo NVARCHAR(30) NOT NULL,
        observacionesCierre NVARCHAR(300) NULL,
        CONSTRAINT UQ_EjecucionOrden_IdOrden UNIQUE(idOrden),
        CONSTRAINT CK_EjecucionOrden_Fechas CHECK(fechaFin IS NULL OR fechaFin >= fechaInicio),
        CONSTRAINT CK_EjecucionOrden_HorasTrabajadas CHECK(horasTrabajadas >= 0),
        CONSTRAINT CK_EjecucionOrden_Resultado CHECK(resultadoEjecucion IN (N'Reparado', N'Parcial', N'No reparado', N'Reprogramado')),
        CONSTRAINT CK_EjecucionOrden_EstadoFinalActivo CHECK(estadoFinalActivo IN (N'Operativo', N'En mantenimiento', N'Dañado', N'Inactivo')),
        CONSTRAINT FK_EjecucionOrden_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE CASCADE
    );
END;
GO

IF OBJECT_ID(N'dbo.OrdenRepuesto', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrdenRepuesto
    (
        idOrdenRepuesto INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrdenRepuesto PRIMARY KEY,
        idOrden INT NOT NULL,
        idRepuesto INT NOT NULL,
        cantidadUsada INT NOT NULL,
        costoUnitarioAplicado DECIMAL(10,2) NOT NULL,
        subtotal AS (CONVERT(DECIMAL(12,2), cantidadUsada * costoUnitarioAplicado)) PERSISTED,
        observaciones NVARCHAR(200) NULL,
        CONSTRAINT UQ_OrdenRepuesto_OrdenRepuesto UNIQUE(idOrden, idRepuesto),
        CONSTRAINT CK_OrdenRepuesto_CantidadUsada CHECK(cantidadUsada > 0),
        CONSTRAINT CK_OrdenRepuesto_CostoUnitarioAplicado CHECK(costoUnitarioAplicado >= 0),
        CONSTRAINT FK_OrdenRepuesto_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE CASCADE,
        CONSTRAINT FK_OrdenRepuesto_Repuesto FOREIGN KEY(idRepuesto) REFERENCES dbo.Repuesto(idRepuesto) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.OrdenHerramienta', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.OrdenHerramienta
    (
        idOrdenHerramienta INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_OrdenHerramienta PRIMARY KEY,
        idOrden INT NOT NULL,
        idHerramienta INT NOT NULL,
        fechaEntrega DATETIME2 NOT NULL,
        fechaDevolucion DATETIME2 NULL,
        estadoDevolucion NVARCHAR(30) NULL,
        observaciones NVARCHAR(200) NULL,
        CONSTRAINT UQ_OrdenHerramienta_OrdenHerramienta UNIQUE(idOrden, idHerramienta),
        CONSTRAINT CK_OrdenHerramienta_Fechas CHECK(fechaDevolucion IS NULL OR fechaDevolucion >= fechaEntrega),
        CONSTRAINT CK_OrdenHerramienta_EstadoDevolucion CHECK(estadoDevolucion IS NULL OR estadoDevolucion IN (N'Buena', N'Dañada', N'Perdida', N'Pendiente')),
        CONSTRAINT FK_OrdenHerramienta_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE CASCADE,
        CONSTRAINT FK_OrdenHerramienta_Herramienta FOREIGN KEY(idHerramienta) REFERENCES dbo.Herramienta(idHerramienta) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.MovimientoInventario', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MovimientoInventario
    (
        idMovimiento INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_MovimientoInventario PRIMARY KEY,
        idRepuesto INT NOT NULL,
        idOrden INT NULL,
        tipoMovimiento NVARCHAR(20) NOT NULL,
        cantidad INT NOT NULL,
        fechaMovimiento DATETIME2 NOT NULL CONSTRAINT DF_MovimientoInventario_FechaMovimiento DEFAULT(SYSDATETIME()),
        motivo NVARCHAR(150) NOT NULL,
        idUsuario INT NOT NULL,
        observaciones NVARCHAR(200) NULL,
        CONSTRAINT CK_MovimientoInventario_TipoMovimiento CHECK(tipoMovimiento IN (N'Entrada', N'Salida', N'Ajuste', N'Devolución')),
        CONSTRAINT CK_MovimientoInventario_Cantidad CHECK(cantidad > 0),
        CONSTRAINT FK_MovimientoInventario_Repuesto FOREIGN KEY(idRepuesto) REFERENCES dbo.Repuesto(idRepuesto) ON DELETE NO ACTION,
        CONSTRAINT FK_MovimientoInventario_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE SET NULL,
        CONSTRAINT FK_MovimientoInventario_Usuario FOREIGN KEY(idUsuario) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.Garantia', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Garantia
    (
        idGarantia INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Garantia PRIMARY KEY,
        idActivo INT NOT NULL,
        idProveedor INT NOT NULL,
        numeroGarantia NVARCHAR(50) NULL,
        fechaInicio DATE NOT NULL,
        fechaVencimiento DATE NOT NULL,
        condiciones NVARCHAR(400) NULL,
        estadoGarantia NVARCHAR(20) NOT NULL CONSTRAINT DF_Garantia_EstadoGarantia DEFAULT(N'Vigente'),
        CONSTRAINT UQ_Garantia_NumeroGarantia UNIQUE(numeroGarantia),
        CONSTRAINT CK_Garantia_Fechas CHECK(fechaVencimiento >= fechaInicio),
        CONSTRAINT CK_Garantia_EstadoGarantia CHECK(estadoGarantia IN (N'Vigente', N'Vencida', N'Usada', N'Cancelada')),
        CONSTRAINT FK_Garantia_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE CASCADE,
        CONSTRAINT FK_Garantia_Proveedor FOREIGN KEY(idProveedor) REFERENCES dbo.Proveedor(idProveedor) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.ServicioExterno', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ServicioExterno
    (
        idServicio INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_ServicioExterno PRIMARY KEY,
        idOrden INT NULL,
        idActivo INT NOT NULL,
        idProveedor INT NOT NULL,
        idGarantia INT NULL,
        fechaSolicitud DATE NOT NULL,
        fechaServicio DATE NULL,
        descripcionServicio NVARCHAR(300) NOT NULL,
        diagnosticoProveedor NVARCHAR(300) NULL,
        aplicaGarantia BIT NOT NULL CONSTRAINT DF_ServicioExterno_AplicaGarantia DEFAULT(0),
        costoServicio DECIMAL(10,2) NOT NULL,
        resultado NVARCHAR(40) NOT NULL,
        CONSTRAINT CK_ServicioExterno_Fechas CHECK(fechaServicio IS NULL OR fechaServicio >= fechaSolicitud),
        CONSTRAINT CK_ServicioExterno_CostoServicio CHECK(costoServicio >= 0),
        CONSTRAINT CK_ServicioExterno_Resultado CHECK(resultado IN (N'Reparado', N'Pendiente', N'No reparado', N'Reemplazado')),
        CONSTRAINT FK_ServicioExterno_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE SET NULL,
        CONSTRAINT FK_ServicioExterno_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE NO ACTION,
        CONSTRAINT FK_ServicioExterno_Proveedor FOREIGN KEY(idProveedor) REFERENCES dbo.Proveedor(idProveedor) ON DELETE NO ACTION,
        CONSTRAINT FK_ServicioExterno_Garantia FOREIGN KEY(idGarantia) REFERENCES dbo.Garantia(idGarantia) ON DELETE SET NULL
    );
END;
GO

IF OBJECT_ID(N'dbo.CostoMantenimiento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.CostoMantenimiento
    (
        idCosto INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_CostoMantenimiento PRIMARY KEY,
        idOrden INT NOT NULL,
        costoRepuestos DECIMAL(12,2) NOT NULL,
        costoManoObra DECIMAL(12,2) NOT NULL,
        costoHerramientas DECIMAL(12,2) NOT NULL,
        costoServicioExterno DECIMAL(12,2) NOT NULL,
        costoTotal AS (CONVERT(DECIMAL(12,2), costoRepuestos + costoManoObra + costoHerramientas + costoServicioExterno)) PERSISTED,
        fechaRegistro DATE NOT NULL CONSTRAINT DF_CostoMantenimiento_FechaRegistro DEFAULT(CONVERT(DATE, GETDATE())),
        idUsuarioRegistra INT NOT NULL,
        CONSTRAINT UQ_CostoMantenimiento_IdOrden UNIQUE(idOrden),
        CONSTRAINT CK_CostoMantenimiento_CostoRepuestos CHECK(costoRepuestos >= 0),
        CONSTRAINT CK_CostoMantenimiento_CostoManoObra CHECK(costoManoObra >= 0),
        CONSTRAINT CK_CostoMantenimiento_CostoHerramientas CHECK(costoHerramientas >= 0),
        CONSTRAINT CK_CostoMantenimiento_CostoServicioExterno CHECK(costoServicioExterno >= 0),
        CONSTRAINT FK_CostoMantenimiento_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE CASCADE,
        CONSTRAINT FK_CostoMantenimiento_UsuarioRegistra FOREIGN KEY(idUsuarioRegistra) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO

IF OBJECT_ID(N'dbo.HistorialMantenimiento', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.HistorialMantenimiento
    (
        idHistorial INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_HistorialMantenimiento PRIMARY KEY,
        idActivo INT NOT NULL,
        idOrden INT NOT NULL,
        idTipoMantenimiento INT NOT NULL,
        fechaIntervencion DATE NOT NULL,
        resumenTrabajo NVARCHAR(400) NOT NULL,
        estadoResultante NVARCHAR(30) NOT NULL,
        costoTotal DECIMAL(12,2) NOT NULL,
        idUsuarioRegistra INT NOT NULL,
        CONSTRAINT UQ_HistorialMantenimiento_IdOrden UNIQUE(idOrden),
        CONSTRAINT CK_HistorialMantenimiento_EstadoResultante CHECK(estadoResultante IN (N'Operativo', N'En mantenimiento', N'Dañado', N'Inactivo')),
        CONSTRAINT CK_HistorialMantenimiento_CostoTotal CHECK(costoTotal >= 0),
        CONSTRAINT FK_HistorialMantenimiento_Activo FOREIGN KEY(idActivo) REFERENCES dbo.Activo(idActivo) ON DELETE NO ACTION,
        CONSTRAINT FK_HistorialMantenimiento_OrdenTrabajo FOREIGN KEY(idOrden) REFERENCES dbo.OrdenTrabajo(idOrden) ON DELETE NO ACTION,
        CONSTRAINT FK_HistorialMantenimiento_Tipo FOREIGN KEY(idTipoMantenimiento) REFERENCES dbo.TipoMantenimiento(idTipoMantenimiento) ON DELETE NO ACTION,
        CONSTRAINT FK_HistorialMantenimiento_UsuarioRegistra FOREIGN KEY(idUsuarioRegistra) REFERENCES dbo.Usuario(idUsuario) ON DELETE NO ACTION
    );
END;
GO


PRINT N'Corrigiendo unicidad opcional en columnas que permiten NULL...';
GO
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Usuario_Correo' AND parent_object_id = OBJECT_ID(N'dbo.Usuario'))
    ALTER TABLE dbo.Usuario DROP CONSTRAINT UQ_Usuario_Correo;
GO
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Proveedor_Ruc' AND parent_object_id = OBJECT_ID(N'dbo.Proveedor'))
    ALTER TABLE dbo.Proveedor DROP CONSTRAINT UQ_Proveedor_Ruc;
GO
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Tecnico_IdUsuario' AND parent_object_id = OBJECT_ID(N'dbo.Tecnico'))
    ALTER TABLE dbo.Tecnico DROP CONSTRAINT UQ_Tecnico_IdUsuario;
GO
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Tecnico_Correo' AND parent_object_id = OBJECT_ID(N'dbo.Tecnico'))
    ALTER TABLE dbo.Tecnico DROP CONSTRAINT UQ_Tecnico_Correo;
GO
IF EXISTS (SELECT 1 FROM sys.key_constraints WHERE name = N'UQ_Activo_NumeroSerie' AND parent_object_id = OBJECT_ID(N'dbo.Activo'))
    ALTER TABLE dbo.Activo DROP CONSTRAINT UQ_Activo_NumeroSerie;
GO

IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Usuario_Correo_NotNull' AND object_id = OBJECT_ID(N'dbo.Usuario'))
    CREATE UNIQUE INDEX UX_Usuario_Correo_NotNull ON dbo.Usuario(correo) WHERE correo IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Proveedor_Ruc_NotNull' AND object_id = OBJECT_ID(N'dbo.Proveedor'))
    CREATE UNIQUE INDEX UX_Proveedor_Ruc_NotNull ON dbo.Proveedor(ruc) WHERE ruc IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Tecnico_IdUsuario_NotNull' AND object_id = OBJECT_ID(N'dbo.Tecnico'))
    CREATE UNIQUE INDEX UX_Tecnico_IdUsuario_NotNull ON dbo.Tecnico(idUsuario) WHERE idUsuario IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Tecnico_Correo_NotNull' AND object_id = OBJECT_ID(N'dbo.Tecnico'))
    CREATE UNIQUE INDEX UX_Tecnico_Correo_NotNull ON dbo.Tecnico(correo) WHERE correo IS NOT NULL;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'UX_Activo_NumeroSerie_NotNull' AND object_id = OBJECT_ID(N'dbo.Activo'))
    CREATE UNIQUE INDEX UX_Activo_NumeroSerie_NotNull ON dbo.Activo(numeroSerie) WHERE numeroSerie IS NOT NULL;
GO

PRINT N'Creando índices auxiliares...';
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_Activo_Estado_Ubicacion' AND object_id = OBJECT_ID(N'dbo.Activo'))
    CREATE INDEX IX_Activo_Estado_Ubicacion ON dbo.Activo(estadoActivo, idUbicacion);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_OrdenTrabajo_Fecha_Estado' AND object_id = OBJECT_ID(N'dbo.OrdenTrabajo'))
    CREATE INDEX IX_OrdenTrabajo_Fecha_Estado ON dbo.OrdenTrabajo(fechaProgramada, estadoOrden);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_SolicitudMantenimiento_Fecha_Estado' AND object_id = OBJECT_ID(N'dbo.SolicitudMantenimiento'))
    CREATE INDEX IX_SolicitudMantenimiento_Fecha_Estado ON dbo.SolicitudMantenimiento(fechaReporte, estadoSolicitud);
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name = N'IX_MovimientoInventario_Repuesto_Fecha' AND object_id = OBJECT_ID(N'dbo.MovimientoInventario'))
    CREATE INDEX IX_MovimientoInventario_Repuesto_Fecha ON dbo.MovimientoInventario(idRepuesto, fechaMovimiento);
GO

PRINT N'Insertando carga inicial operativa...';
GO

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Administrador', N'Administra usuarios, catálogos y configuración general del sistema.', 5, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Administrador');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Gerente de mantenimiento', N'Supervisa planes, solicitudes, órdenes, técnicos y resultados.', 4, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Gerente de mantenimiento');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Planificador', N'Programa mantenimientos preventivos y organiza cargas de trabajo.', 4, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Planificador');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Técnico', N'Ejecuta actividades de mantenimiento y registra avances.', 3, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Técnico');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Operador', N'Reporta fallas y consulta el estado de las solicitudes.', 2, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Operador');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Almacén', N'Registra movimientos de repuestos y disponibilidad de recursos.', 3, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Almacén');

    INSERT INTO dbo.Rol(nombreRol, descripcion, nivelAcceso, estadoRol)
    SELECT N'Finanzas', N'Consulta y registra costos asociados al mantenimiento.', 3, N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE nombreRol = N'Finanzas');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'admin.sistema', N'7F2C8D9E9E6D6B1A3B2C4D5E6F708192A3B4C5D6E7F8091A2B3C4D5E6F708192', N'Laura', N'Rivas Mendoza', N'laura.rivas@manteni.com', idRol, N'Activo', '2026-01-08'
    FROM dbo.Rol WHERE nombreRol = N'Administrador'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'admin.sistema');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'gerencia.mantenimiento', N'2E4A6C8E0A1B3D5F7092B4D6F801A3C5E7F90A2C4E6F80B1D3F5A7C9E0B2D4F6', N'Carlos', N'Gaitán Herrera', N'carlos.gaitan@manteni.com', idRol, N'Activo', '2026-01-10'
    FROM dbo.Rol WHERE nombreRol = N'Gerente de mantenimiento'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'planificador.pm', N'9A8B7C6D5E4F3210A9B8C7D6E5F4039281A0B9C8D7E6F504132231405968778', N'Jorge', N'Bermúdez Salinas', N'jorge.bermudez@manteni.com', idRol, N'Activo', '2026-01-12'
    FROM dbo.Rol WHERE nombreRol = N'Planificador'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'tec.mecanico', N'4D3C2B1A0F9E8D7C6B5A4938271605F4E3D2C1B0A99887766554433221100FFE', N'Miguel', N'Castro López', N'miguel.castro@manteni.com', idRol, N'Activo', '2026-01-15'
    FROM dbo.Rol WHERE nombreRol = N'Técnico'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'tec.mecanico');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'tec.electrico', N'A1B2C3D4E5F60718293A4B5C6D7E8F90AB1C2D3E4F5061728394A5B6C7D8E9F0', N'Andrea', N'Pérez Duarte', N'andrea.perez@manteni.com', idRol, N'Activo', '2026-01-16'
    FROM dbo.Rol WHERE nombreRol = N'Técnico'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'tec.electrico');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'operador.linea1', N'00112233445566778899AABBCCDDEEFF102132435465768798A9BACBDCEDFE0F', N'Róger', N'Mendoza Ruiz', N'roger.mendoza@manteni.com', idRol, N'Activo', '2026-01-18'
    FROM dbo.Rol WHERE nombreRol = N'Operador'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'almacen.repuestos', N'CAFEBABE11223344556677889900AABBCCDDEEFF102030405060708090A0B0C0D', N'Sandra', N'Navarro Mejía', N'sandra.navarro@manteni.com', idRol, N'Activo', '2026-01-20'
    FROM dbo.Rol WHERE nombreRol = N'Almacén'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'almacen.repuestos');

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT N'finanzas.costos', N'DEADBEEF0102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D', N'Patricia', N'Leiva Solórzano', N'patricia.leiva@manteni.com', idRol, N'Activo', '2026-01-22'
    FROM dbo.Rol WHERE nombreRol = N'Finanzas'
    AND NOT EXISTS (SELECT 1 FROM dbo.Usuario WHERE nombreUsuario = N'finanzas.costos');

    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Planta de Producción Línea 1', N'Planta', N'Nave principal, sector norte', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Planta de Producción Línea 1');
    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Taller de Mantenimiento', N'Taller', N'Edificio técnico, costado oeste', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento');
    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Bodega de Repuestos', N'Bodega', N'Bodega central, estanterías A-D', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Bodega de Repuestos');
    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Cuarto Eléctrico Principal', N'Planta', N'Subestación interna, tablero general', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Cuarto Eléctrico Principal');
    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Patio de Carga', N'Patio', N'Zona de carga y descarga', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Patio de Carga');
    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT N'Oficina de Operaciones', N'Oficina', N'Administración operativa', N'Activa'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion WHERE nombreUbicacion = N'Oficina de Operaciones');

    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT N'Suministros Industriales de Nicaragua', N'J0310000004512', N'+50522553344', N'ventas@suministrosindustriales.ni', N'Carretera Norte, Managua', N'Mixto', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor WHERE ruc = N'J0310000004512');
    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT N'Automatización y Control del Pacífico', N'J0310000007839', N'+50522778855', N'servicio@automatizacionpacifico.ni', N'Bolonia, Managua', N'Servicios', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor WHERE ruc = N'J0310000007839');
    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT N'Repuestos Técnicos Centroamericanos', N'J0310000006621', N'+50522446677', N'almacen@repuestostecnicos.ni', N'Mercado Mayoreo, Managua', N'Repuestos', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor WHERE ruc = N'J0310000006621');
    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT N'Equipos y Motores del Norte', N'J0310000009146', N'+50527123310', N'garantias@equiposmotores.ni', N'Carretera a Masaya, Managua', N'Garantía', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor WHERE ruc = N'J0310000009146');
    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT N'TecnoServicio Industrial Managua', N'J0310000010528', N'+50522664488', N'contacto@tecnoservicioindustrial.ni', N'Zona industrial Portezuelo', N'Servicios', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor WHERE ruc = N'J0310000010528');

    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT N'TEC-001', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'tec.mecanico'), N'Miguel', N'Castro López', N'Mecánica', N'+50588881201', N'miguel.castro@manteni.com', 220.00, N'Disponible', '2024-03-15'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico WHERE codigoTecnico = N'TEC-001');
    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT N'TEC-002', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'tec.electrico'), N'Andrea', N'Pérez Duarte', N'Eléctrica', N'+50588881202', N'andrea.perez@manteni.com', 240.00, N'Ocupado', '2023-08-01'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico WHERE codigoTecnico = N'TEC-002');
    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT N'TEC-003', NULL, N'Ernesto', N'Sánchez Flores', N'Electrónica', N'+50588881203', N'ernesto.sanchez@manteni.com', 260.00, N'Disponible', '2022-11-20'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico WHERE codigoTecnico = N'TEC-003');
    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT N'TEC-004', NULL, N'Karina', N'Torres Valle', N'Industrial', N'+50588881204', N'karina.torres@manteni.com', 230.00, N'Disponible', '2025-02-10'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico WHERE codigoTecnico = N'TEC-004');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-001', N'Compresor de aire principal', N'Máquina', N'Atlas Copco', N'GA 37+', N'AC-GA37-2021-1187', '2021-06-18', N'Operativo', N'Crítica',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Planta de Producción Línea 1'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000004512'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), '2026-02-01'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-001');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-002', N'Banda transportadora línea 1', N'Máquina', N'Interroll', N'BM-2200', N'IR-BM2200-2022-0409', '2022-02-11', N'En mantenimiento', N'Alta',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Planta de Producción Línea 1'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000006621'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), '2026-02-02'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-002');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-003', N'Tablero eléctrico general', N'Equipo', N'Schneider Electric', N'Prisma P', N'SE-PRISMA-2020-7741', '2020-09-05', N'Operativo', N'Crítica',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Cuarto Eléctrico Principal'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000007839'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), '2026-02-03'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-003');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-004', N'Montacargas eléctrico 2.5 toneladas', N'Vehículo', N'Toyota', N'8FBE25', N'TY-8FBE25-2021-2981', '2021-11-23', N'Operativo', N'Alta',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Patio de Carga'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000009146'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), '2026-02-04'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-004');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-005', N'Bomba centrífuga de agua fría', N'Máquina', N'Grundfos', N'NB 50-200', N'GF-NB50200-2023-6612', '2023-04-12', N'Operativo', N'Media',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Planta de Producción Línea 1'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000004512'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), '2026-02-05'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-005');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-006', N'UPS de respaldo sala de control', N'Equipo', N'APC', N'Smart-UPS SRT 6000', N'APC-SRT6000-2022-3307', '2022-07-19', N'Dañado', N'Alta',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Oficina de Operaciones'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000010528'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), '2026-02-06'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-006');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-007', N'Taladro de banco industrial', N'Herramienta', N'Bosch', N'PBD 40', N'BOS-PBD40-2024-0955', '2024-05-03', N'Operativo', N'Media',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000006621'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'almacen.repuestos'), '2026-02-07'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-007');

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT N'ACT-008', N'Extractor de ventilación industrial', N'Equipo', N'Soler & Palau', N'CHGT-900', N'SP-CHGT900-2023-5410', '2023-08-28', N'Operativo', N'Media',
           (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Planta de Producción Línea 1'),
           (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000004512'),
           (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), '2026-02-08'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo WHERE codigoActivo = N'ACT-008');

    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-001', N'Filtro de aire industrial 1/2 pulg.', N'Filtro para sistema neumático del compresor.', N'Unidad', 18, 6, 520.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000006621'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-001');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-002', N'Rodamiento 6205-2RS', N'Rodamiento sellado para poleas y motores.', N'Unidad', 24, 8, 185.50, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000006621'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-002');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-003', N'Banda V A-47', N'Banda de transmisión para equipos rotativos.', N'Unidad', 12, 5, 310.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000006621'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-003');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-004', N'Contactor trifásico 32A', N'Contactor para tableros de potencia.', N'Unidad', 6, 3, 1450.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000007839'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-004');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-005', N'Aceite hidráulico ISO VG 46', N'Aceite para sistemas hidráulicos de montacargas.', N'Litro', 40, 15, 155.75, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000004512'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-005');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-006', N'Batería sellada 12V 9Ah', N'Batería para UPS y equipos de respaldo.', N'Unidad', 4, 6, 680.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000010528'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-006');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-007', N'Sensor inductivo M18 PNP', N'Sensor para detección de posición en banda transportadora.', N'Unidad', 7, 4, 890.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000007839'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-007');
    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT N'REP-008', N'Empaque mecánico 1 pulg.', N'Empaque para bomba centrífuga.', N'Unidad', 9, 4, 430.00, (SELECT idProveedor FROM dbo.Proveedor WHERE ruc = N'J0310000004512'), N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto WHERE codigoRepuesto = N'REP-008');

    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-001', N'Llave dinamométrica 20-200 Nm', N'Manual', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2024-01-12'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-001');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-002', N'Multímetro digital True RMS', N'Medición', N'En uso', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2024-02-18'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-002');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-003', N'Pinza amperimétrica 600A', N'Medición', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2023-09-11'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-003');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-004', N'Extractor de rodamientos', N'Especial', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2023-05-22'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-004');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-005', N'Taladro inalámbrico industrial', N'Eléctrica', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2024-04-16'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-005');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-006', N'Kit de bloqueo y etiquetado LOTO', N'Seguridad', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Bodega de Repuestos'), '2024-06-02'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-006');
    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT N'HER-007', N'Cámara termográfica portátil', N'Medición', N'Disponible', (SELECT idUbicacion FROM dbo.Ubicacion WHERE nombreUbicacion = N'Taller de Mantenimiento'), '2025-01-14'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta WHERE codigoHerramienta = N'HER-007');

    INSERT INTO dbo.TipoMantenimiento(nombreTipo, descripcion, estadoTipo)
    SELECT N'Preventivo', N'Mantenimiento programado para reducir fallas y conservar disponibilidad.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Preventivo');
    INSERT INTO dbo.TipoMantenimiento(nombreTipo, descripcion, estadoTipo)
    SELECT N'Correctivo', N'Mantenimiento generado por falla, anomalía o interrupción del servicio.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo');

    INSERT INTO dbo.Prioridad(nombrePrioridad, tiempoRespuestaHoras, descripcion, estadoPrioridad)
    SELECT N'Crítica', 2, N'Atención inmediata por impacto directo en producción o seguridad.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Prioridad WHERE nombrePrioridad = N'Crítica');
    INSERT INTO dbo.Prioridad(nombrePrioridad, tiempoRespuestaHoras, descripcion, estadoPrioridad)
    SELECT N'Alta', 8, N'Atención durante el mismo turno de operación.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Prioridad WHERE nombrePrioridad = N'Alta');
    INSERT INTO dbo.Prioridad(nombrePrioridad, tiempoRespuestaHoras, descripcion, estadoPrioridad)
    SELECT N'Media', 24, N'Atención programada dentro del día siguiente.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Prioridad WHERE nombrePrioridad = N'Media');
    INSERT INTO dbo.Prioridad(nombrePrioridad, tiempoRespuestaHoras, descripcion, estadoPrioridad)
    SELECT N'Baja', 72, N'Atención programable sin impacto inmediato.', N'Activo'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Prioridad WHERE nombrePrioridad = N'Baja');

    INSERT INTO dbo.PlanMantenimiento(codigoPlan, idActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, idUsuarioCreador)
    SELECT N'PLAN-001', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-001'), N'Inspección mensual del compresor', N'Revisión de filtros, presión de trabajo, fugas y temperatura de operación.', 1, N'Mes', '2026-02-01', NULL, '2026-06-01', '2026-05-01', N'Activo', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-001');
    INSERT INTO dbo.PlanMantenimiento(codigoPlan, idActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, idUsuarioCreador)
    SELECT N'PLAN-002', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-002'), N'Revisión quincenal de banda transportadora', N'Inspección de tensión, rodillos, sensores y alineación.', 2, N'Semana', '2026-02-01', NULL, '2026-06-10', '2026-05-27', N'Activo', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-002');
    INSERT INTO dbo.PlanMantenimiento(codigoPlan, idActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, idUsuarioCreador)
    SELECT N'PLAN-003', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-003'), N'Termografía trimestral de tablero general', N'Inspección térmica, torque y limpieza interna de gabinete.', 3, N'Mes', '2026-02-15', NULL, '2026-08-15', '2026-05-15', N'Activo', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-003');
    INSERT INTO dbo.PlanMantenimiento(codigoPlan, idActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, idUsuarioCreador)
    SELECT N'PLAN-004', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-004'), N'Mantenimiento mensual de montacargas', N'Revisión de batería, frenos, dirección, sistema hidráulico y niveles.', 1, N'Mes', '2026-02-01', NULL, '2026-06-05', '2026-05-05', N'Activo', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-004');

    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Revisar filtro de admisión', N'Inspeccionar saturación del filtro y reemplazar si supera condición aceptable.', 0.50, 1, 0, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-001'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Revisar filtro de admisión');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Verificar presión y fugas', N'Comprobar presión de salida y detectar fugas en conexiones principales.', 0.75, 2, 0, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-001'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Verificar presión y fugas');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Alinear banda y rodillos', N'Revisar alineación de la banda, tensión y estado de rodillos.', 1.25, 1, 1, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-002'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Alinear banda y rodillos');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Probar sensores de posición', N'Validar señal de sensores inductivos y respuesta de parada de seguridad.', 0.80, 2, 1, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-002'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Probar sensores de posición');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Realizar inspección termográfica', N'Registrar puntos calientes en barras, breakers y contactores.', 1.50, 1, 1, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-003'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Realizar inspección termográfica');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Ajustar conexiones principales', N'Verificar torque de conexiones y limpiar polvo interno del tablero.', 1.00, 2, 1, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-003'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Ajustar conexiones principales');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Revisar sistema hidráulico', N'Inspeccionar mangueras, fugas y nivel de aceite hidráulico.', 1.00, 1, 0, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-004'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Revisar sistema hidráulico');
    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT p.idPlan, N'Probar frenos y dirección', N'Validar condición de frenos, dirección y luces de seguridad.', 0.75, 2, 0, N'Activa' FROM dbo.PlanMantenimiento p WHERE p.codigoPlan = N'PLAN-004'
    AND NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva t WHERE t.idPlan = p.idPlan AND t.nombreTarea = N'Probar frenos y dirección');

    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT N'SOL-001', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-002'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Alta'), '2026-05-20T07:35:00', N'Ruido irregular en rodillo motriz y desviación lateral de banda.', N'Convertida en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), N'Se detuvo la línea durante 12 minutos para inspección inicial.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-001');
    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT N'SOL-002', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-006'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Crítica'), '2026-05-21T09:10:00', N'UPS emite alarma continua y no sostiene carga al hacer prueba de respaldo.', N'Convertida en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), N'Se reporta riesgo de pérdida de respaldo en sala de control.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-002');
    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT N'SOL-003', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-005'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-22T14:25:00', N'Goteo visible en sello mecánico de bomba de agua fría.', N'Aprobada', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), N'El caudal se mantiene estable, pero se requiere atención programada.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-003');
    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT N'SOL-004', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-003'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Alta'), '2026-05-24T10:45:00', N'Temperatura elevada en contactor de alimentación secundaria.', N'Atendida', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento'), N'Se encontró punto caliente durante inspección termográfica.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-004');
    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT N'SOL-005', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-004'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-25T16:30:00', N'Fuga leve en conexión hidráulica del montacargas.', N'Convertida en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'operador.linea1'), N'Equipo continúa operativo con restricción de uso pesado.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-005');

    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-001', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-001'), NULL, (SELECT idPlan FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-001'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Preventivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-01T08:00:00', '2026-05-02', N'Cerrada', N'Ejecución de inspección mensual del compresor principal.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-001');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-002', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-002'), (SELECT idSolicitud FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-001'), NULL, (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Alta'), '2026-05-20T08:05:00', '2026-05-20', N'Cerrada', N'Corrección de desviación y ruido en sistema motriz de banda transportadora.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-002');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-003', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-006'), (SELECT idSolicitud FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-002'), NULL, (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Crítica'), '2026-05-21T09:25:00', '2026-05-21', N'En proceso', N'Diagnóstico y sustitución parcial de baterías del UPS de respaldo.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-003');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-004', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-003'), NULL, (SELECT idPlan FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-003'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Preventivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Alta'), '2026-05-15T08:15:00', '2026-05-16', N'Cerrada', N'Termografía trimestral y ajuste de conexiones del tablero general.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-004');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-005', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-004'), (SELECT idSolicitud FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-005'), NULL, (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-25T17:00:00', '2026-05-26', N'Asignada', N'Corrección de fuga hidráulica en montacargas eléctrico.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-005');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-006', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-002'), NULL, (SELECT idPlan FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-002'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Preventivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-27T07:40:00', '2026-05-28', N'Pendiente', N'Revisión quincenal de banda transportadora.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-006');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-007', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-005'), (SELECT idSolicitud FROM dbo.SolicitudMantenimiento WHERE codigoSolicitud = N'SOL-003'), NULL, (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Correctivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-22T15:00:00', '2026-05-23', N'Cerrada', N'Reemplazo de empaque mecánico y verificación de fuga en bomba.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'gerencia.mantenimiento')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-007');
    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT N'OT-008', (SELECT idActivo FROM dbo.Activo WHERE codigoActivo = N'ACT-004'), NULL, (SELECT idPlan FROM dbo.PlanMantenimiento WHERE codigoPlan = N'PLAN-004'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo = N'Preventivo'), (SELECT idPrioridad FROM dbo.Prioridad WHERE nombrePrioridad = N'Media'), '2026-05-05T08:00:00', '2026-05-06', N'Cerrada', N'Revisión mensual de sistema hidráulico, frenos y dirección de montacargas.', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario = N'planificador.pm')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo WHERE codigoOrden = N'OT-008');

    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'), '2026-05-01T08:20:00', N'Responsable', N'Finalizada', N'Ejecución completada según plan.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'), '2026-05-20T08:10:00', N'Responsable', N'Finalizada', N'Ajuste mecánico y cambio de rodamiento.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-003'), '2026-05-20T08:20:00', N'Apoyo', N'Finalizada', N'Revisión de sensor de posición.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-003'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-002'), '2026-05-21T09:35:00', N'Responsable', N'Activa', N'Revisión eléctrica en curso.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-002'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-002'), '2026-05-15T08:45:00', N'Responsable', N'Finalizada', N'Inspección eléctrica completada.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-002'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-005'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-004'), '2026-05-25T17:20:00', N'Responsable', N'Activa', N'Intervención programada para el siguiente turno.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-005') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-004'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-006'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'), '2026-05-27T08:10:00', N'Responsable', N'Activa', N'Programada.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-006') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'), '2026-05-22T15:15:00', N'Responsable', N'Finalizada', N'Reemplazo completado.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-001'));
    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), (SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-004'), '2026-05-05T08:20:00', N'Responsable', N'Finalizada', N'Revisión completada.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008') AND idTecnico=(SELECT idTecnico FROM dbo.Tecnico WHERE codigoTecnico=N'TEC-004'));

    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo, observacionesCierre)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), '2026-05-02T08:00:00', '2026-05-02T10:10:00', N'Filtro de admisión con saturación media y presión dentro de rango.', N'Se limpió carcasa, se sustituyó filtro y se comprobó presión sin fugas.', 2.17, N'Reparado', N'Operativo', N'Compresor queda operativo.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'));
    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo, observacionesCierre)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), '2026-05-20T08:30:00', '2026-05-20T12:15:00', N'Rodamiento del rodillo motriz con desgaste y sensor de posición desajustado.', N'Se reemplazó rodamiento, se alineó banda, se ajustó sensor inductivo y se realizaron pruebas de operación.', 3.75, N'Reparado', N'Operativo', N'Línea opera sin ruido irregular.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'));
    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo, observacionesCierre)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), '2026-05-16T08:00:00', '2026-05-16T11:20:00', N'Punto caliente detectado en contactor secundario por falso contacto.', N'Se aplicó bloqueo LOTO, se ajustaron conexiones, se limpió tablero y se verificó temperatura posterior.', 3.33, N'Reparado', N'Operativo', N'Temperatura normalizada después de ajuste.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'));
    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo, observacionesCierre)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), '2026-05-23T09:00:00', '2026-05-23T11:05:00', N'Empaque mecánico con desgaste y fuga en unión de bomba.', N'Se reemplazó empaque, se reapretaron conexiones y se probó bomba durante 30 minutos.', 2.08, N'Reparado', N'Operativo', N'No se observó fuga al cierre.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'));
    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo, observacionesCierre)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), '2026-05-06T08:00:00', '2026-05-06T10:30:00', N'Aceite hidráulico en nivel bajo y mangueras sin daño visible.', N'Se completó nivel de aceite hidráulico, se revisaron frenos, dirección y luces de seguridad.', 2.50, N'Reparado', N'Operativo', N'Montacargas queda disponible para operación.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'));

    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-001'), 1, 520.00, N'Filtro reemplazado durante mantenimiento mensual.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-001'));
    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-002'), 2, 185.50, N'Rodamientos reemplazados en rodillo motriz.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-002'));
    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-007'), 1, 890.00, N'Sensor ajustado y reemplazado por daño en cableado.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-007'));
    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-004'), 1, 1450.00, N'Contactor sustituido por falso contacto interno.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-004'));
    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-008'), 1, 430.00, N'Empaque mecánico reemplazado.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-008'));
    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-005'), 4, 155.75, N'Relleno de aceite hidráulico.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-005'));

    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-001'), '2026-05-02T07:50:00', '2026-05-02T10:20:00', N'Buena', N'Retornada sin novedad.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-001'));
    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-004'), '2026-05-20T08:20:00', '2026-05-20T12:25:00', N'Buena', N'Extractor utilizado para retiro de rodamiento.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-004'));
    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-007'), '2026-05-16T07:40:00', '2026-05-16T11:30:00', N'Buena', N'Uso en inspección termográfica.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-007'));
    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-006'), '2026-05-16T07:40:00', '2026-05-16T11:30:00', N'Buena', N'Aplicado bloqueo de seguridad.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-006'));
    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-002'), '2026-05-21T09:40:00', NULL, N'Pendiente', N'Herramienta asignada a diagnóstico eléctrico en curso.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-002'));
    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), (SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-001'), '2026-05-23T08:45:00', '2026-05-23T11:15:00', N'Buena', N'Retornada sin novedad.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007') AND idHerramienta=(SELECT idHerramienta FROM dbo.Herramienta WHERE codigoHerramienta=N'HER-001'));

    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 20, '2026-04-01T08:10:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-001'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 28, '2026-04-01T08:15:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-002'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 12, '2026-04-01T08:20:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-003'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 7, '2026-04-01T08:25:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-004'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 44, '2026-04-01T08:30:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-005'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 4, '2026-04-01T08:35:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Stock actual por debajo del mínimo para reposición.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-006'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 8, '2026-04-01T08:40:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-007'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, NULL, N'Entrada', 10, '2026-04-01T08:45:00', N'Inventario inicial', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Carga inicial de almacén.' FROM dbo.Repuesto r WHERE r.codigoRepuesto=N'REP-008'
    AND NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idRepuesto=r.idRepuesto AND tipoMovimiento=N'Entrada' AND motivo=N'Inventario inicial');

    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-001'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), N'Salida', 1, '2026-05-02T09:30:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Filtro entregado para OT-001.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-001') AND tipoMovimiento=N'Salida');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-002'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), N'Salida', 2, '2026-05-20T10:05:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Rodamientos entregados para OT-002.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-002') AND tipoMovimiento=N'Salida');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-007'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), N'Salida', 1, '2026-05-20T10:20:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Sensor entregado para OT-002.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-007') AND tipoMovimiento=N'Salida');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-004'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), N'Salida', 1, '2026-05-16T09:10:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Contactor entregado para OT-004.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-004') AND tipoMovimiento=N'Salida');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-008'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), N'Salida', 1, '2026-05-23T09:25:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Empaque entregado para OT-007.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-008') AND tipoMovimiento=N'Salida');
    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT (SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-005'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), N'Salida', 4, '2026-05-06T09:00:00', N'Uso en orden', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'almacen.repuestos'), N'Aceite hidráulico entregado para OT-008.'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.MovimientoInventario WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008') AND idRepuesto=(SELECT idRepuesto FROM dbo.Repuesto WHERE codigoRepuesto=N'REP-005') AND tipoMovimiento=N'Salida');

    INSERT INTO dbo.Garantia(idActivo, idProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-001'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000004512'), N'GAR-AC-2021-1187', '2021-06-18', '2026-06-18', N'Cubre defectos de fabricación en componentes mayores del compresor.', N'Vigente'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Garantia WHERE numeroGarantia=N'GAR-AC-2021-1187');
    INSERT INTO dbo.Garantia(idActivo, idProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-004'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000009146'), N'GAR-MT-2021-2981', '2021-11-23', '2026-11-23', N'Cubre tren motriz, controlador y componentes eléctricos principales.', N'Vigente'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Garantia WHERE numeroGarantia=N'GAR-MT-2021-2981');
    INSERT INTO dbo.Garantia(idActivo, idProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-006'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000010528'), N'GAR-UPS-2022-3307', '2022-07-19', '2025-07-19', N'Cubre electrónica interna; baterías con cobertura limitada.', N'Vencida'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Garantia WHERE numeroGarantia=N'GAR-UPS-2022-3307');
    INSERT INTO dbo.Garantia(idActivo, idProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-005'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000004512'), N'GAR-BM-2023-6612', '2023-04-12', '2027-04-12', N'Cubre defectos de fabricación en cuerpo de bomba y motor.', N'Vigente'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Garantia WHERE numeroGarantia=N'GAR-BM-2023-6612');

    INSERT INTO dbo.ServicioExterno(idOrden, idActivo, idProveedor, idGarantia, fechaSolicitud, fechaServicio, descripcionServicio, diagnosticoProveedor, aplicaGarantia, costoServicio, resultado)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003'), (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-006'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000010528'), (SELECT idGarantia FROM dbo.Garantia WHERE numeroGarantia=N'GAR-UPS-2022-3307'), '2026-05-21', NULL, N'Diagnóstico especializado de UPS y banco de baterías.', N'Baterías con pérdida de capacidad y módulo de carga requiere prueba extendida.', 0, 1800.00, N'Pendiente'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ServicioExterno WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-003'));
    INSERT INTO dbo.ServicioExterno(idOrden, idActivo, idProveedor, idGarantia, fechaSolicitud, fechaServicio, descripcionServicio, diagnosticoProveedor, aplicaGarantia, costoServicio, resultado)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-003'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000007839'), NULL, '2026-05-15', '2026-05-16', N'Soporte técnico en evaluación térmica de tablero general.', N'Se recomienda cambio de contactor y reapriete de conexiones principales.', 0, 1250.00, N'Reparado'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ServicioExterno WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'));
    INSERT INTO dbo.ServicioExterno(idOrden, idActivo, idProveedor, idGarantia, fechaSolicitud, fechaServicio, descripcionServicio, diagnosticoProveedor, aplicaGarantia, costoServicio, resultado)
    SELECT NULL, (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-001'), (SELECT idProveedor FROM dbo.Proveedor WHERE ruc=N'J0310000004512'), (SELECT idGarantia FROM dbo.Garantia WHERE numeroGarantia=N'GAR-AC-2021-1187'), '2026-05-18', '2026-05-19', N'Revisión externa de eficiencia del compresor.', N'Equipo dentro de parámetros, se recomienda mantener inspección mensual.', 1, 0.00, N'Reparado'
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ServicioExterno WHERE descripcionServicio=N'Revisión externa de eficiencia del compresor.' AND fechaSolicitud='2026-05-18');

    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), 520.00, 477.40, 0.00, 0.00, '2026-05-02', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'));
    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), 1261.00, 1811.25, 0.00, 0.00, '2026-05-20', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'));
    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), 1450.00, 799.20, 0.00, 1250.00, '2026-05-16', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'));
    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), 430.00, 457.60, 0.00, 0.00, '2026-05-23', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'));
    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), 623.00, 575.00, 0.00, 0.00, '2026-05-06', (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'));

    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-001'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo=N'Preventivo'), '2026-05-02', N'Inspección mensual completada; filtro reemplazado y sistema sin fugas.', N'Operativo', (SELECT costoTotal FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001')), (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-001'));
    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-002'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo=N'Correctivo'), '2026-05-20', N'Se corrigió desviación de banda, se reemplazaron rodamientos y sensor inductivo.', N'Operativo', (SELECT costoTotal FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002')), (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-002'));
    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-003'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo=N'Preventivo'), '2026-05-16', N'Termografía y ajuste de conexiones; contactor reemplazado por calentamiento.', N'Operativo', (SELECT costoTotal FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004')), (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-004'));
    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-005'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo=N'Correctivo'), '2026-05-23', N'Empaque mecánico reemplazado y bomba verificada sin fuga.', N'Operativo', (SELECT costoTotal FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007')), (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-007'));
    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT (SELECT idActivo FROM dbo.Activo WHERE codigoActivo=N'ACT-004'), (SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'), (SELECT idTipoMantenimiento FROM dbo.TipoMantenimiento WHERE nombreTipo=N'Preventivo'), '2026-05-06', N'Revisión de montacargas completada; aceite hidráulico completado y frenos probados.', N'Operativo', (SELECT costoTotal FROM dbo.CostoMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008')), (SELECT idUsuario FROM dbo.Usuario WHERE nombreUsuario=N'finanzas.costos')
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento WHERE idOrden=(SELECT idOrden FROM dbo.OrdenTrabajo WHERE codigoOrden=N'OT-008'));

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    DECLARE @MensajeError NVARCHAR(4000) = ERROR_MESSAGE();
    DECLARE @SeveridadError INT = ERROR_SEVERITY();
    DECLARE @EstadoError INT = ERROR_STATE();
    RAISERROR(@MensajeError, @SeveridadError, @EstadoError);
END CATCH;
GO


PRINT N'Insertando carga operativa ampliada para alimentar la base de datos...';
GO

BEGIN TRY
    BEGIN TRANSACTION;

    INSERT INTO dbo.Ubicacion(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    SELECT v.nombreUbicacion, v.tipoUbicacion, v.direccionDetalle, v.estadoUbicacion
    FROM (VALUES
        (N'Planta de Producción Línea 2', N'Planta', N'Nave principal, sector sur', N'Activa'),
        (N'Área de Empaque', N'Planta', N'Sector de empaque primario y secundario', N'Activa'),
        (N'Cuarto de Compresores', N'Planta', N'Zona técnica posterior a línea de producción', N'Activa'),
        (N'Bodega de Herramientas', N'Bodega', N'Bodega interna del taller de mantenimiento', N'Activa'),
        (N'Área de Servicios Generales', N'Otro', N'Zona de bombas, ventilación y servicios auxiliares', N'Activa')
    ) AS v(nombreUbicacion, tipoUbicacion, direccionDetalle, estadoUbicacion)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Ubicacion u WHERE u.nombreUbicacion = v.nombreUbicacion);

    INSERT INTO dbo.Proveedor(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    SELECT v.nombreProveedor, v.ruc, v.telefono, v.correo, v.direccion, v.tipoProveedor, v.estadoProveedor
    FROM (VALUES
        (N'Hidráulica y Neumática Industrial', N'J0310000011194', N'+50522995510', N'servicio@hidraulicaneumatica.ni', N'Carretera Norte, Managua', N'Repuestos', N'Activo'),
        (N'Soluciones de Energía y Respaldo', N'J0310000012458', N'+50522667791', N'soporte@energiarespaldo.ni', N'Los Robles, Managua', N'Servicios', N'Activo'),
        (N'Motores, Bandas y Transmisiones', N'J0310000013765', N'+50522501984', N'ventas@mbtransmisiones.ni', N'Ciudad Jardín, Managua', N'Mixto', N'Activo'),
        (N'Seguridad Industrial del Pacífico', N'J0310000014873', N'+50522480237', N'ventas@seguridadpacifico.ni', N'Carretera a Masaya, Managua', N'Repuestos', N'Activo')
    ) AS v(nombreProveedor, ruc, telefono, correo, direccion, tipoProveedor, estadoProveedor)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Proveedor p WHERE p.ruc = v.ruc);

    INSERT INTO dbo.Usuario(nombreUsuario, contrasenaHash, nombres, apellidos, correo, idRol, estadoUsuario, fechaCreacion)
    SELECT v.nombreUsuario, v.contrasenaHash, v.nombres, v.apellidos, v.correo, r.idRol, v.estadoUsuario, v.fechaCreacion
    FROM (VALUES
        (N'operador.linea2', N'6D8A4C2E7B9F1032547698A0C1D2E3F405162738495A6B7C8D9E0F1122334455', N'Marvin', N'Escobar Torres', N'marvin.escobar@operaciones.local', N'Operador', N'Activo', CONVERT(DATE,'2026-02-01')),
        (N'operador.empaque', N'5C7E9A1B3D4F60718293A4B5C6D7E8F90123456789ABCDEF0011223344556677', N'Karla', N'Salinas Vega', N'karla.salinas@operaciones.local', N'Operador', N'Activo', CONVERT(DATE,'2026-02-03')),
        (N'tec.electronico', N'3A5C7E9F112233445566778899AABBCCDDEEFF0102030405060708090A0B0C0D', N'Nelson', N'Aguilar Pineda', N'nelson.aguilar@mantenimiento.local', N'Técnico', N'Activo', CONVERT(DATE,'2026-02-05')),
        (N'tec.industrial', N'8899AABBCCDDEEFF00112233445566778899AABBCCDDEEFF0011223344556677', N'Elena', N'Guzmán Molina', N'elena.guzman@mantenimiento.local', N'Técnico', N'Activo', CONVERT(DATE,'2026-02-07')),
        (N'supervisor.turno', N'7711AA22BB33CC44DD55EE66FF77889900AABBCCDDEEFF1122334455667788', N'Héctor', N'Morales Cárdenas', N'hector.morales@operaciones.local', N'Gerente de mantenimiento', N'Activo', CONVERT(DATE,'2026-02-09'))
    ) AS v(nombreUsuario, contrasenaHash, nombres, apellidos, correo, nombreRol, estadoUsuario, fechaCreacion)
    INNER JOIN dbo.Rol r ON r.nombreRol = v.nombreRol
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Usuario u WHERE u.nombreUsuario = v.nombreUsuario);

    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT v.codigoTecnico, u.idUsuario, v.nombres, v.apellidos, v.especialidad, v.telefono, v.correo, v.tarifaHora, v.estadoTecnico, v.fechaContratacion
    FROM (VALUES
        (N'TEC-005', N'tec.electronico', N'Nelson', N'Aguilar Pineda', N'Electrónica', N'+50588551240', N'nelson.aguilar@mantenimiento.local', CONVERT(DECIMAL(10,2), 132.00), N'Disponible', CONVERT(DATE,'2026-02-05')),
        (N'TEC-006', N'tec.industrial', N'Elena', N'Guzmán Molina', N'Industrial', N'+50588884516', N'elena.guzman@mantenimiento.local', CONVERT(DECIMAL(10,2), 128.00), N'Disponible', CONVERT(DATE,'2026-02-07'))
    ) AS v(codigoTecnico, nombreUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    LEFT JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuario
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico t WHERE t.codigoTecnico = v.codigoTecnico);

    INSERT INTO dbo.Tecnico(codigoTecnico, idUsuario, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    SELECT v.codigoTecnico, NULL, v.nombres, v.apellidos, v.especialidad, v.telefono, v.correo, v.tarifaHora, v.estadoTecnico, v.fechaContratacion
    FROM (VALUES
        (N'TEC-007', N'Ramiro', N'Silva Duarte', N'Mecánica', N'+50587553322', NULL, CONVERT(DECIMAL(10,2), 115.00), N'Disponible', CONVERT(DATE,'2026-02-14')),
        (N'TEC-008', N'Claudia', N'López Fajardo', N'Eléctrica', N'+50587224431', NULL, CONVERT(DECIMAL(10,2), 119.50), N'Disponible', CONVERT(DATE,'2026-02-18'))
    ) AS v(codigoTecnico, nombres, apellidos, especialidad, telefono, correo, tarifaHora, estadoTecnico, fechaContratacion)
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Tecnico t WHERE t.codigoTecnico = v.codigoTecnico);

    INSERT INTO dbo.Activo(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, idUbicacion, idProveedor, idUsuarioResponsable, fechaRegistro)
    SELECT v.codigoActivo, v.nombreActivo, v.tipoActivo, v.marca, v.modelo, v.numeroSerie, v.fechaAdquisicion, v.estadoActivo, v.criticidad, u.idUbicacion, p.idProveedor, usr.idUsuario, v.fechaRegistro
    FROM (VALUES
        (N'ACT-009', N'Envasadora automática de 6 boquillas', N'Máquina', N'Tetra Pak', N'EA-6B', N'TP-EA6B-2021-7741', CONVERT(DATE,'2021-08-09'), N'Operativo', N'Crítica', N'Planta de Producción Línea 2', N'Suministros Industriales de Nicaragua', N'operador.linea2', CONVERT(DATE,'2026-02-12')),
        (N'ACT-010', N'Selladora térmica de empaque', N'Máquina', N'Bosch', N'ST-420', N'BS-ST420-2022-1198', CONVERT(DATE,'2022-01-17'), N'Operativo', N'Alta', N'Área de Empaque', N'Automatización y Control del Pacífico', N'operador.empaque', CONVERT(DATE,'2026-02-12')),
        (N'ACT-011', N'Compresor auxiliar 15 HP', N'Equipo', N'Ingersoll Rand', N'IRN15K', N'IRN15K-2020-5021', CONVERT(DATE,'2020-11-20'), N'En mantenimiento', N'Alta', N'Cuarto de Compresores', N'Suministros Industriales de Nicaragua', N'gerencia.mantenimiento', CONVERT(DATE,'2026-02-14')),
        (N'ACT-012', N'Bomba de vacío línea 2', N'Equipo', N'Busch', N'R5-0400', N'BUS-R50400-2021-8860', CONVERT(DATE,'2021-03-25'), N'Operativo', N'Alta', N'Planta de Producción Línea 2', N'Hidráulica y Neumática Industrial', N'operador.linea2', CONVERT(DATE,'2026-02-15')),
        (N'ACT-013', N'Panel HMI de envasado', N'Equipo', N'Siemens', N'KTP700', N'SIE-KTP700-2023-4908', CONVERT(DATE,'2023-05-10'), N'Operativo', N'Media', N'Planta de Producción Línea 2', N'Automatización y Control del Pacífico', N'operador.linea2', CONVERT(DATE,'2026-02-16')),
        (N'ACT-014', N'Extractor industrial de calor', N'Equipo', N'Greenheck', N'EX-250', N'GH-EX250-2020-2215', CONVERT(DATE,'2020-09-06'), N'Dañado', N'Media', N'Área de Servicios Generales', N'TecnoServicio Industrial Managua', N'supervisor.turno', CONVERT(DATE,'2026-02-17')),
        (N'ACT-015', N'Transportador de rodillos área de empaque', N'Máquina', N'Interroll', N'TR-900', N'INT-TR900-2021-4407', CONVERT(DATE,'2021-12-02'), N'Operativo', N'Media', N'Área de Empaque', N'Motores, Bandas y Transmisiones', N'operador.empaque', CONVERT(DATE,'2026-02-18')),
        (N'ACT-016', N'Generador eléctrico de respaldo', N'Equipo', N'Caterpillar', N'DE88', N'CAT-DE88-2019-3105', CONVERT(DATE,'2019-06-28'), N'Operativo', N'Crítica', N'Área de Servicios Generales', N'Soluciones de Energía y Respaldo', N'gerencia.mantenimiento', CONVERT(DATE,'2026-02-19'))
    ) AS v(codigoActivo, nombreActivo, tipoActivo, marca, modelo, numeroSerie, fechaAdquisicion, estadoActivo, criticidad, nombreUbicacion, nombreProveedor, nombreUsuarioResponsable, fechaRegistro)
    INNER JOIN dbo.Ubicacion u ON u.nombreUbicacion = v.nombreUbicacion
    LEFT JOIN dbo.Proveedor p ON p.nombreProveedor = v.nombreProveedor
    LEFT JOIN dbo.Usuario usr ON usr.nombreUsuario = v.nombreUsuarioResponsable
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Activo a WHERE a.codigoActivo = v.codigoActivo);

    INSERT INTO dbo.Repuesto(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, idProveedor, estadoRepuesto)
    SELECT v.codigoRepuesto, v.nombreRepuesto, v.descripcion, v.unidadMedida, v.stockActual, v.stockMinimo, v.costoUnitario, p.idProveedor, v.estadoRepuesto
    FROM (VALUES
        (N'REP-009', N'Banda transportadora 2 pulgadas', N'Banda industrial para transportador de empaque.', N'Metro', 32, 10, CONVERT(DECIMAL(10,2), 245.00), N'Motores, Bandas y Transmisiones', N'Activo'),
        (N'REP-010', N'Válvula neumática 5/2', N'Válvula para actuadores neumáticos de línea.', N'Unidad', 18, 6, CONVERT(DECIMAL(10,2), 385.00), N'Hidráulica y Neumática Industrial', N'Activo'),
        (N'REP-011', N'Manguera hidráulica 3/8', N'Manguera de alta presión para bomba y actuadores.', N'Metro', 25, 8, CONVERT(DECIMAL(10,2), 180.00), N'Hidráulica y Neumática Industrial', N'Activo'),
        (N'REP-012', N'Contactor 24VDC', N'Contactor para circuitos de control industrial.', N'Unidad', 7, 4, CONVERT(DECIMAL(10,2), 690.00), N'Automatización y Control del Pacífico', N'Activo'),
        (N'REP-013', N'Batería UPS 12V 9Ah', N'Batería sellada para módulos UPS.', N'Unidad', 16, 8, CONVERT(DECIMAL(10,2), 920.00), N'Soluciones de Energía y Respaldo', N'Activo'),
        (N'REP-014', N'Rodillo de acero galvanizado', N'Rodillo de reemplazo para transportador.', N'Unidad', 20, 6, CONVERT(DECIMAL(10,2), 410.00), N'Motores, Bandas y Transmisiones', N'Activo'),
        (N'REP-015', N'Juego de fusibles NH00', N'Fusibles para tablero y protección de motor.', N'Caja', 9, 3, CONVERT(DECIMAL(10,2), 760.00), N'Suministros Industriales de Nicaragua', N'Activo'),
        (N'REP-016', N'Lámpara piloto 24V', N'Indicador luminoso para tablero de control.', N'Unidad', 30, 10, CONVERT(DECIMAL(10,2), 95.00), N'Automatización y Control del Pacífico', N'Activo')
    ) AS v(codigoRepuesto, nombreRepuesto, descripcion, unidadMedida, stockActual, stockMinimo, costoUnitario, nombreProveedor, estadoRepuesto)
    LEFT JOIN dbo.Proveedor p ON p.nombreProveedor = v.nombreProveedor
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Repuesto r WHERE r.codigoRepuesto = v.codigoRepuesto);

    INSERT INTO dbo.Herramienta(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, idUbicacion, fechaAdquisicion)
    SELECT v.codigoHerramienta, v.nombreHerramienta, v.tipoHerramienta, v.estadoHerramienta, u.idUbicacion, v.fechaAdquisicion
    FROM (VALUES
        (N'HER-008', N'Cámara termográfica', N'Medición', N'Disponible', N'Taller de Mantenimiento', CONVERT(DATE,'2024-04-12')),
        (N'HER-009', N'Llave dinamométrica 1/2', N'Manual', N'Disponible', N'Bodega de Herramientas', CONVERT(DATE,'2023-08-30')),
        (N'HER-010', N'Extractor de rodamientos', N'Especial', N'Disponible', N'Bodega de Herramientas', CONVERT(DATE,'2022-10-21')),
        (N'HER-011', N'Pinza amperimétrica', N'Medición', N'En uso', N'Taller de Mantenimiento', CONVERT(DATE,'2023-02-14')),
        (N'HER-012', N'Taladro inalámbrico industrial', N'Eléctrica', N'Disponible', N'Bodega de Herramientas', CONVERT(DATE,'2024-01-11')),
        (N'HER-013', N'Kit de bloqueo y etiquetado', N'Seguridad', N'Disponible', N'Taller de Mantenimiento', CONVERT(DATE,'2023-11-02'))
    ) AS v(codigoHerramienta, nombreHerramienta, tipoHerramienta, estadoHerramienta, nombreUbicacion, fechaAdquisicion)
    INNER JOIN dbo.Ubicacion u ON u.nombreUbicacion = v.nombreUbicacion
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Herramienta h WHERE h.codigoHerramienta = v.codigoHerramienta);

    INSERT INTO dbo.PlanMantenimiento(codigoPlan, idActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, idUsuarioCreador)
    SELECT v.codigoPlan, a.idActivo, v.nombrePlan, v.descripcionPlan, v.frecuenciaValor, v.unidadFrecuencia, v.fechaInicio, v.fechaFin, v.proximaFechaProgramada, v.ultimaFechaGenerada, v.estadoPlan, u.idUsuario
    FROM (VALUES
        (N'PM-009', N'ACT-009', N'Lubricación y limpieza de envasadora', N'Limpieza de boquillas, verificación de sellos y lubricación de guías.', 15, N'Día', CONVERT(DATE,'2026-02-20'), NULL, CONVERT(DATE,'2026-06-05'), CONVERT(DATE,'2026-05-21'), N'Activo', N'planificador.pm'),
        (N'PM-010', N'ACT-010', N'Inspección de sellado térmico', N'Revisión de resistencias, temperatura de mordazas y sensores de seguridad.', 1, N'Mes', CONVERT(DATE,'2026-02-22'), NULL, CONVERT(DATE,'2026-06-12'), CONVERT(DATE,'2026-05-12'), N'Activo', N'planificador.pm'),
        (N'PM-011', N'ACT-011', N'Mantenimiento de compresor auxiliar', N'Revisión de aceite, filtros, drenaje de condensados y vibración.', 1, N'Mes', CONVERT(DATE,'2026-02-24'), NULL, CONVERT(DATE,'2026-06-14'), CONVERT(DATE,'2026-05-14'), N'Activo', N'planificador.pm'),
        (N'PM-012', N'ACT-012', N'Revisión de bomba de vacío', N'Inspección de aspas, nivel de aceite, fugas y presión de vacío.', 2, N'Mes', CONVERT(DATE,'2026-02-25'), NULL, CONVERT(DATE,'2026-06-18'), CONVERT(DATE,'2026-04-18'), N'Activo', N'planificador.pm'),
        (N'PM-013', N'ACT-016', N'Prueba mensual de generador', N'Arranque en vacío, revisión de combustible, voltaje, carga y transferencia.', 1, N'Mes', CONVERT(DATE,'2026-03-01'), NULL, CONVERT(DATE,'2026-06-20'), CONVERT(DATE,'2026-05-20'), N'Activo', N'planificador.pm')
    ) AS v(codigoPlan, codigoActivo, nombrePlan, descripcionPlan, frecuenciaValor, unidadFrecuencia, fechaInicio, fechaFin, proximaFechaProgramada, ultimaFechaGenerada, estadoPlan, nombreUsuarioCreador)
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    INNER JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuarioCreador
    WHERE NOT EXISTS (SELECT 1 FROM dbo.PlanMantenimiento pm WHERE pm.codigoPlan = v.codigoPlan);

    INSERT INTO dbo.TareaPreventiva(idPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    SELECT pm.idPlan, v.nombreTarea, v.descripcionTarea, v.tiempoEstimadoHoras, v.ordenEjecucion, v.requiereParo, v.estadoTarea
    FROM (VALUES
        (N'PM-009', N'Revisar boquillas de dosificación', N'Inspeccionar obstrucciones, goteos y desgaste de sellos.', CONVERT(DECIMAL(6,2), 1.25), 1, 1, N'Activa'),
        (N'PM-009', N'Lubricar guías lineales', N'Aplicar lubricante industrial en guías y revisar juego mecánico.', CONVERT(DECIMAL(6,2), 0.75), 2, 1, N'Activa'),
        (N'PM-010', N'Verificar temperatura de mordazas', N'Medir temperatura real y comparar contra setpoint operativo.', CONVERT(DECIMAL(6,2), 1.00), 1, 0, N'Activa'),
        (N'PM-010', N'Revisar sensores de seguridad', N'Probar enclavamientos y paro de emergencia.', CONVERT(DECIMAL(6,2), 0.75), 2, 0, N'Activa'),
        (N'PM-011', N'Drenar condensados', N'Purgar condensados y revisar línea de descarga.', CONVERT(DECIMAL(6,2), 0.50), 1, 0, N'Activa'),
        (N'PM-011', N'Medir vibración del motor', N'Registrar vibración radial y axial del motor.', CONVERT(DECIMAL(6,2), 0.75), 2, 0, N'Activa'),
        (N'PM-012', N'Revisar presión de vacío', N'Medir presión y verificar estabilidad en operación.', CONVERT(DECIMAL(6,2), 0.75), 1, 0, N'Activa'),
        (N'PM-013', N'Ejecutar prueba de transferencia', N'Probar transferencia automática y retorno a red.', CONVERT(DECIMAL(6,2), 1.50), 1, 1, N'Activa')
    ) AS v(codigoPlan, nombreTarea, descripcionTarea, tiempoEstimadoHoras, ordenEjecucion, requiereParo, estadoTarea)
    INNER JOIN dbo.PlanMantenimiento pm ON pm.codigoPlan = v.codigoPlan
    WHERE NOT EXISTS (SELECT 1 FROM dbo.TareaPreventiva tp WHERE tp.idPlan = pm.idPlan AND tp.nombreTarea = v.nombreTarea);

    INSERT INTO dbo.SolicitudMantenimiento(codigoSolicitud, idActivo, idTipoMantenimiento, idPrioridad, fechaReporte, descripcionFalla, estadoSolicitud, idUsuarioReporta, observaciones)
    SELECT v.codigoSolicitud, a.idActivo, tm.idTipoMantenimiento, pr.idPrioridad, v.fechaReporte, v.descripcionFalla, v.estadoSolicitud, u.idUsuario, v.observaciones
    FROM (VALUES
        (N'SOL-009', N'ACT-009', N'Correctivo', N'Alta', CONVERT(DATETIME2,'2026-05-27T07:35:00'), N'Goteo en boquilla número 4 durante el arranque de línea.', N'Convertida en orden', N'operador.linea2', N'Se detectó desperdicio de producto al iniciar turno.'),
        (N'SOL-010', N'ACT-010', N'Correctivo', N'Media', CONVERT(DATETIME2,'2026-05-28T10:20:00'), N'Sellado irregular en empaque secundario.', N'Convertida en orden', N'operador.empaque', N'Se solicita revisión de temperatura y presión.'),
        (N'SOL-011', N'ACT-011', N'Correctivo', N'Alta', CONVERT(DATETIME2,'2026-05-29T06:50:00'), N'Caída de presión en compresor auxiliar.', N'Convertida en orden', N'supervisor.turno', N'Equipo quedó en condición de mantenimiento.'),
        (N'SOL-012', N'ACT-014', N'Correctivo', N'Crítica', CONVERT(DATETIME2,'2026-05-29T14:10:00'), N'Extractor detenido y aumento de temperatura en área de servicios.', N'Aprobada', N'supervisor.turno', N'Pendiente de programación por disponibilidad de repuesto.'),
        (N'SOL-013', N'ACT-015', N'Correctivo', N'Media', CONVERT(DATETIME2,'2026-05-30T09:25:00'), N'Rodillo con ruido y vibración en salida de empaque.', N'Convertida en orden', N'operador.empaque', N'Revisar rodillo guía y alineación.'),
        (N'SOL-014', N'ACT-013', N'Correctivo', N'Baja', CONVERT(DATETIME2,'2026-05-31T11:40:00'), N'Pantalla HMI presenta demora al cambiar de receta.', N'Pendiente', N'operador.linea2', N'No detiene operación, requiere revisión programada.')
    ) AS v(codigoSolicitud, codigoActivo, nombreTipo, nombrePrioridad, fechaReporte, descripcionFalla, estadoSolicitud, nombreUsuarioReporta, observaciones)
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    INNER JOIN dbo.TipoMantenimiento tm ON tm.nombreTipo = v.nombreTipo
    INNER JOIN dbo.Prioridad pr ON pr.nombrePrioridad = v.nombrePrioridad
    INNER JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuarioReporta
    WHERE NOT EXISTS (SELECT 1 FROM dbo.SolicitudMantenimiento sm WHERE sm.codigoSolicitud = v.codigoSolicitud);

    INSERT INTO dbo.OrdenTrabajo(codigoOrden, idActivo, idSolicitud, idPlan, idTipoMantenimiento, idPrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, idUsuarioCreador)
    SELECT v.codigoOrden, a.idActivo, sm.idSolicitud, pm.idPlan, tm.idTipoMantenimiento, pr.idPrioridad, v.fechaCreacion, v.fechaProgramada, v.estadoOrden, v.descripcionTrabajo, u.idUsuario
    FROM (VALUES
        (N'OT-009', N'ACT-009', NULL, N'PM-009', N'Preventivo', N'Media', CONVERT(DATETIME2,'2026-05-21T08:10:00'), CONVERT(DATE,'2026-06-05'), N'Asignada', N'Mantenimiento preventivo de boquillas y guías de envasadora.', N'planificador.pm'),
        (N'OT-010', N'ACT-009', N'SOL-009', NULL, N'Correctivo', N'Alta', CONVERT(DATETIME2,'2026-05-27T08:05:00'), CONVERT(DATE,'2026-05-27'), N'Cerrada', N'Corrección de goteo en boquilla de llenado.', N'gerencia.mantenimiento'),
        (N'OT-011', N'ACT-010', N'SOL-010', NULL, N'Correctivo', N'Media', CONVERT(DATETIME2,'2026-05-28T11:00:00'), CONVERT(DATE,'2026-05-29'), N'En proceso', N'Revisión de sellado térmico y ajuste de temperatura.', N'gerencia.mantenimiento'),
        (N'OT-012', N'ACT-011', N'SOL-011', NULL, N'Correctivo', N'Alta', CONVERT(DATETIME2,'2026-05-29T07:20:00'), CONVERT(DATE,'2026-05-29'), N'Cerrada', N'Revisión de presión, filtros y drenaje de compresor auxiliar.', N'gerencia.mantenimiento'),
        (N'OT-013', N'ACT-012', NULL, N'PM-012', N'Preventivo', N'Media', CONVERT(DATETIME2,'2026-05-30T08:00:00'), CONVERT(DATE,'2026-06-18'), N'Pendiente', N'Mantenimiento bimestral de bomba de vacío.', N'planificador.pm'),
        (N'OT-014', N'ACT-015', N'SOL-013', NULL, N'Correctivo', N'Media', CONVERT(DATETIME2,'2026-05-30T10:05:00'), CONVERT(DATE,'2026-05-31'), N'Cerrada', N'Cambio de rodillo y alineación de transportador de empaque.', N'gerencia.mantenimiento'),
        (N'OT-015', N'ACT-016', NULL, N'PM-013', N'Preventivo', N'Alta', CONVERT(DATETIME2,'2026-05-20T09:00:00'), CONVERT(DATE,'2026-06-20'), N'Asignada', N'Prueba mensual de generador eléctrico de respaldo.', N'planificador.pm'),
        (N'OT-016', N'ACT-010', NULL, N'PM-010', N'Preventivo', N'Media', CONVERT(DATETIME2,'2026-05-12T09:10:00'), CONVERT(DATE,'2026-06-12'), N'Pendiente', N'Inspección mensual del sistema de sellado térmico.', N'planificador.pm')
    ) AS v(codigoOrden, codigoActivo, codigoSolicitud, codigoPlan, nombreTipo, nombrePrioridad, fechaCreacion, fechaProgramada, estadoOrden, descripcionTrabajo, nombreUsuarioCreador)
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    LEFT JOIN dbo.SolicitudMantenimiento sm ON sm.codigoSolicitud = v.codigoSolicitud
    LEFT JOIN dbo.PlanMantenimiento pm ON pm.codigoPlan = v.codigoPlan
    INNER JOIN dbo.TipoMantenimiento tm ON tm.nombreTipo = v.nombreTipo
    INNER JOIN dbo.Prioridad pr ON pr.nombrePrioridad = v.nombrePrioridad
    INNER JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuarioCreador
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenTrabajo ot WHERE ot.codigoOrden = v.codigoOrden);

    INSERT INTO dbo.AsignacionOrden(idOrden, idTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    SELECT ot.idOrden, tec.idTecnico, v.fechaAsignacion, v.rolEnOrden, v.estadoAsignacion, v.observaciones
    FROM (VALUES
        (N'OT-009', N'TEC-006', CONVERT(DATETIME2,'2026-05-21T08:30:00'), N'Responsable', N'Activa', N'Asignación preventiva para línea 2.'),
        (N'OT-010', N'TEC-007', CONVERT(DATETIME2,'2026-05-27T08:20:00'), N'Responsable', N'Finalizada', N'Corrección mecánica de boquilla.'),
        (N'OT-011', N'TEC-008', CONVERT(DATETIME2,'2026-05-28T11:20:00'), N'Responsable', N'Activa', N'Ajuste eléctrico y térmico.'),
        (N'OT-012', N'TEC-005', CONVERT(DATETIME2,'2026-05-29T07:35:00'), N'Apoyo', N'Finalizada', N'Diagnóstico electrónico de protección.'),
        (N'OT-012', N'TEC-001', CONVERT(DATETIME2,'2026-05-29T07:35:00'), N'Responsable', N'Finalizada', N'Intervención mecánica de compresor.'),
        (N'OT-013', N'TEC-001', CONVERT(DATETIME2,'2026-05-30T08:20:00'), N'Responsable', N'Activa', N'Programado para bomba de vacío.'),
        (N'OT-014', N'TEC-006', CONVERT(DATETIME2,'2026-05-30T10:30:00'), N'Responsable', N'Finalizada', N'Alineación industrial de transportador.'),
        (N'OT-015', N'TEC-008', CONVERT(DATETIME2,'2026-05-20T09:20:00'), N'Responsable', N'Activa', N'Prueba eléctrica de generador.'),
        (N'OT-016', N'TEC-008', CONVERT(DATETIME2,'2026-05-12T09:20:00'), N'Responsable', N'Activa', N'Inspección preventiva de sellado.')
    ) AS v(codigoOrden, codigoTecnico, fechaAsignacion, rolEnOrden, estadoAsignacion, observaciones)
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Tecnico tec ON tec.codigoTecnico = v.codigoTecnico
    WHERE NOT EXISTS (SELECT 1 FROM dbo.AsignacionOrden ao WHERE ao.idOrden = ot.idOrden AND ao.idTecnico = tec.idTecnico);

    INSERT INTO dbo.EjecucionOrden(idOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo)
    SELECT ot.idOrden, v.fechaInicio, v.fechaFin, v.diagnostico, v.trabajoRealizado, v.horasTrabajadas, v.resultadoEjecucion, v.estadoFinalActivo
    FROM (VALUES
        (N'OT-010', CONVERT(DATETIME2,'2026-05-27T08:45:00'), CONVERT(DATETIME2,'2026-05-27T11:10:00'), N'Sello de boquilla desgastado y guía con residuo acumulado.', N'Se reemplazó sello, se limpió boquilla y se calibró dosificación.', CONVERT(DECIMAL(6,2),2.42), N'Reparado', N'Operativo'),
        (N'OT-012', CONVERT(DATETIME2,'2026-05-29T07:45:00'), CONVERT(DATETIME2,'2026-05-29T12:25:00'), N'Filtro saturado y válvula de drenaje con restricción.', N'Se reemplazó filtro, se limpió drenaje y se verificó presión de trabajo.', CONVERT(DECIMAL(6,2),4.67), N'Reparado', N'Operativo'),
        (N'OT-014', CONVERT(DATETIME2,'2026-05-31T08:00:00'), CONVERT(DATETIME2,'2026-05-31T12:05:00'), N'Rodillo guía con rodamiento dañado y banda levemente desalineada.', N'Se cambió rodillo, se alineó banda y se probó operación sin vibración.', CONVERT(DECIMAL(6,2),4.08), N'Reparado', N'Operativo')
    ) AS v(codigoOrden, fechaInicio, fechaFin, diagnostico, trabajoRealizado, horasTrabajadas, resultadoEjecucion, estadoFinalActivo)
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    WHERE NOT EXISTS (SELECT 1 FROM dbo.EjecucionOrden eo WHERE eo.idOrden = ot.idOrden);

    INSERT INTO dbo.OrdenRepuesto(idOrden, idRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    SELECT ot.idOrden, r.idRepuesto, v.cantidadUsada, v.costoUnitarioAplicado, v.observaciones
    FROM (VALUES
        (N'OT-010', N'REP-010', 1, CONVERT(DECIMAL(10,2),385.00), N'Válvula revisada y reemplazada por fuga de dosificación.'),
        (N'OT-012', N'REP-001', 1, CONVERT(DECIMAL(10,2),520.00), N'Filtro reemplazado en compresor auxiliar.'),
        (N'OT-012', N'REP-010', 1, CONVERT(DECIMAL(10,2),385.00), N'Válvula de drenaje reemplazada.'),
        (N'OT-014', N'REP-014', 2, CONVERT(DECIMAL(10,2),410.00), N'Rodillos reemplazados por vibración.'),
        (N'OT-015', N'REP-015', 1, CONVERT(DECIMAL(10,2),760.00), N'Juego de fusibles reservado para prueba de generador.'),
        (N'OT-016', N'REP-012', 1, CONVERT(DECIMAL(10,2),690.00), N'Contactor disponible para mantenimiento preventivo de sellado.')
    ) AS v(codigoOrden, codigoRepuesto, cantidadUsada, costoUnitarioAplicado, observaciones)
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Repuesto r ON r.codigoRepuesto = v.codigoRepuesto
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenRepuesto ore WHERE ore.idOrden = ot.idOrden AND ore.idRepuesto = r.idRepuesto);

    INSERT INTO dbo.OrdenHerramienta(idOrden, idHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    SELECT ot.idOrden, h.idHerramienta, v.fechaEntrega, v.fechaDevolucion, v.estadoDevolucion, v.observaciones
    FROM (VALUES
        (N'OT-010', N'HER-009', CONVERT(DATETIME2,'2026-05-27T08:35:00'), CONVERT(DATETIME2,'2026-05-27T11:30:00'), N'Buena', N'Llave usada para ajuste de boquilla.'),
        (N'OT-011', N'HER-008', CONVERT(DATETIME2,'2026-05-28T11:30:00'), NULL, N'Pendiente', N'Cámara asignada para verificar temperatura de sellado.'),
        (N'OT-012', N'HER-011', CONVERT(DATETIME2,'2026-05-29T07:40:00'), CONVERT(DATETIME2,'2026-05-29T12:40:00'), N'Buena', N'Mediciones eléctricas de protección.'),
        (N'OT-014', N'HER-010', CONVERT(DATETIME2,'2026-05-31T07:50:00'), CONVERT(DATETIME2,'2026-05-31T12:20:00'), N'Buena', N'Extractor usado para desmontar rodillo.'),
        (N'OT-015', N'HER-013', CONVERT(DATETIME2,'2026-06-20T08:00:00'), NULL, N'Pendiente', N'Kit reservado para prueba de generador.')
    ) AS v(codigoOrden, codigoHerramienta, fechaEntrega, fechaDevolucion, estadoDevolucion, observaciones)
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Herramienta h ON h.codigoHerramienta = v.codigoHerramienta
    WHERE NOT EXISTS (SELECT 1 FROM dbo.OrdenHerramienta oh WHERE oh.idOrden = ot.idOrden AND oh.idHerramienta = h.idHerramienta);

    INSERT INTO dbo.MovimientoInventario(idRepuesto, idOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, idUsuario, observaciones)
    SELECT r.idRepuesto, ot.idOrden, v.tipoMovimiento, v.cantidad, v.fechaMovimiento, v.motivo, usr.idUsuario, v.observaciones
    FROM (VALUES
        (N'REP-009', NULL, N'Entrada', 32, CONVERT(DATETIME2,'2026-04-10T08:00:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de banda transportadora para línea de empaque.'),
        (N'REP-010', NULL, N'Entrada', 18, CONVERT(DATETIME2,'2026-04-10T08:10:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de válvulas neumáticas.'),
        (N'REP-011', NULL, N'Entrada', 25, CONVERT(DATETIME2,'2026-04-10T08:20:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de manguera hidráulica.'),
        (N'REP-012', NULL, N'Entrada', 7, CONVERT(DATETIME2,'2026-04-10T08:30:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de contactores de control.'),
        (N'REP-013', NULL, N'Entrada', 16, CONVERT(DATETIME2,'2026-04-10T08:40:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de baterías UPS.'),
        (N'REP-014', NULL, N'Entrada', 20, CONVERT(DATETIME2,'2026-04-10T08:50:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de rodillos para transportador.'),
        (N'REP-015', NULL, N'Entrada', 9, CONVERT(DATETIME2,'2026-04-10T09:00:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de fusibles para tableros.'),
        (N'REP-016', NULL, N'Entrada', 30, CONVERT(DATETIME2,'2026-04-10T09:10:00'), N'Inventario inicial ampliado', N'almacen.repuestos', N'Ingreso de lámparas piloto.'),
        (N'REP-010', N'OT-010', N'Salida', 1, CONVERT(DATETIME2,'2026-05-27T09:05:00'), N'Uso en orden', N'almacen.repuestos', N'Válvula entregada para corregir goteo de boquilla.'),
        (N'REP-001', N'OT-012', N'Salida', 1, CONVERT(DATETIME2,'2026-05-29T08:05:00'), N'Uso en orden', N'almacen.repuestos', N'Filtro usado en compresor auxiliar.'),
        (N'REP-010', N'OT-012', N'Salida', 1, CONVERT(DATETIME2,'2026-05-29T08:10:00'), N'Uso en orden', N'almacen.repuestos', N'Válvula de drenaje usada en compresor auxiliar.'),
        (N'REP-014', N'OT-014', N'Salida', 2, CONVERT(DATETIME2,'2026-05-31T08:15:00'), N'Uso en orden', N'almacen.repuestos', N'Rodillos usados en transportador de empaque.'),
        (N'REP-009', NULL, N'Ajuste', 3, CONVERT(DATETIME2,'2026-05-18T15:00:00'), N'Ajuste por conteo físico', N'almacen.repuestos', N'Ajuste realizado después de inventario cíclico.'),
        (N'REP-013', NULL, N'Devolución', 2, CONVERT(DATETIME2,'2026-05-25T16:30:00'), N'Devolución a bodega', N'almacen.repuestos', N'Baterías retiradas de reserva y devueltas a bodega.')
    ) AS v(codigoRepuesto, codigoOrden, tipoMovimiento, cantidad, fechaMovimiento, motivo, nombreUsuario, observaciones)
    INNER JOIN dbo.Repuesto r ON r.codigoRepuesto = v.codigoRepuesto
    LEFT JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Usuario usr ON usr.nombreUsuario = v.nombreUsuario
    WHERE NOT EXISTS (
        SELECT 1 FROM dbo.MovimientoInventario mi
        WHERE mi.idRepuesto = r.idRepuesto
          AND ISNULL(mi.idOrden, -1) = ISNULL(ot.idOrden, -1)
          AND mi.tipoMovimiento = v.tipoMovimiento
          AND mi.fechaMovimiento = v.fechaMovimiento
    );

    INSERT INTO dbo.Garantia(idActivo, idProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    SELECT a.idActivo, p.idProveedor, v.numeroGarantia, v.fechaInicio, v.fechaVencimiento, v.condiciones, v.estadoGarantia
    FROM (VALUES
        (N'ACT-009', N'Suministros Industriales de Nicaragua', N'GAR-ENV-2021-7741', CONVERT(DATE,'2021-08-09'), CONVERT(DATE,'2026-08-09'), N'Cubre sistema dosificador, servomotores y tablero principal.', N'Vigente'),
        (N'ACT-010', N'Automatización y Control del Pacífico', N'GAR-SEL-2022-1198', CONVERT(DATE,'2022-01-17'), CONVERT(DATE,'2026-01-17'), N'Cubre resistencias y componentes de control de sellado.', N'Vencida'),
        (N'ACT-013', N'Automatización y Control del Pacífico', N'GAR-HMI-2023-4908', CONVERT(DATE,'2023-05-10'), CONVERT(DATE,'2027-05-10'), N'Cubre pantalla, fuente y electrónica interna del HMI.', N'Vigente'),
        (N'ACT-016', N'Soluciones de Energía y Respaldo', N'GAR-GEN-2019-3105', CONVERT(DATE,'2019-06-28'), CONVERT(DATE,'2024-06-28'), N'Cubre alternador y controlador; garantía vencida por tiempo.', N'Vencida')
    ) AS v(codigoActivo, nombreProveedor, numeroGarantia, fechaInicio, fechaVencimiento, condiciones, estadoGarantia)
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    INNER JOIN dbo.Proveedor p ON p.nombreProveedor = v.nombreProveedor
    WHERE NOT EXISTS (SELECT 1 FROM dbo.Garantia g WHERE g.numeroGarantia = v.numeroGarantia);

    INSERT INTO dbo.ServicioExterno(idOrden, idActivo, idProveedor, idGarantia, fechaSolicitud, fechaServicio, descripcionServicio, diagnosticoProveedor, aplicaGarantia, costoServicio, resultado)
    SELECT ot.idOrden, a.idActivo, p.idProveedor, g.idGarantia, v.fechaSolicitud, v.fechaServicio, v.descripcionServicio, v.diagnosticoProveedor, v.aplicaGarantia, v.costoServicio, v.resultado
    FROM (VALUES
        (N'OT-011', N'ACT-010', N'Automatización y Control del Pacífico', N'GAR-SEL-2022-1198', CONVERT(DATE,'2026-05-28'), NULL, N'Calibración especializada del control de temperatura de selladora.', N'Requiere prueba térmica extendida antes del cierre.', 0, CONVERT(DECIMAL(10,2),950.00), N'Pendiente'),
        (N'OT-015', N'ACT-016', N'Soluciones de Energía y Respaldo', N'GAR-GEN-2019-3105', CONVERT(DATE,'2026-06-20'), NULL, N'Prueba de transferencia automática de generador.', N'Pendiente ejecución por calendario preventivo.', 0, CONVERT(DECIMAL(10,2),1200.00), N'Pendiente'),
        (NULL, N'ACT-013', N'Automatización y Control del Pacífico', N'GAR-HMI-2023-4908', CONVERT(DATE,'2026-05-31'), NULL, N'Revisión preventiva de panel HMI por respuesta lenta.', N'Pendiente diagnóstico de firmware y comunicación.', 1, CONVERT(DECIMAL(10,2),0.00), N'Pendiente')
    ) AS v(codigoOrden, codigoActivo, nombreProveedor, numeroGarantia, fechaSolicitud, fechaServicio, descripcionServicio, diagnosticoProveedor, aplicaGarantia, costoServicio, resultado)
    LEFT JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    INNER JOIN dbo.Proveedor p ON p.nombreProveedor = v.nombreProveedor
    LEFT JOIN dbo.Garantia g ON g.numeroGarantia = v.numeroGarantia
    WHERE NOT EXISTS (SELECT 1 FROM dbo.ServicioExterno se WHERE se.descripcionServicio = v.descripcionServicio AND se.fechaSolicitud = v.fechaSolicitud);

    INSERT INTO dbo.CostoMantenimiento(idOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, idUsuarioRegistra)
    SELECT ot.idOrden, v.costoRepuestos, v.costoManoObra, v.costoHerramientas, v.costoServicioExterno, v.fechaRegistro, u.idUsuario
    FROM (VALUES
        (N'OT-010', CONVERT(DECIMAL(12,2),385.00), CONVERT(DECIMAL(12,2),278.30), CONVERT(DECIMAL(12,2),0.00), CONVERT(DECIMAL(12,2),0.00), CONVERT(DATE,'2026-05-27'), N'finanzas.costos'),
        (N'OT-012', CONVERT(DECIMAL(12,2),905.00), CONVERT(DECIMAL(12,2),558.30), CONVERT(DECIMAL(12,2),0.00), CONVERT(DECIMAL(12,2),0.00), CONVERT(DATE,'2026-05-29'), N'finanzas.costos'),
        (N'OT-014', CONVERT(DECIMAL(12,2),820.00), CONVERT(DECIMAL(12,2),522.24), CONVERT(DECIMAL(12,2),0.00), CONVERT(DECIMAL(12,2),0.00), CONVERT(DATE,'2026-05-31'), N'finanzas.costos')
    ) AS v(codigoOrden, costoRepuestos, costoManoObra, costoHerramientas, costoServicioExterno, fechaRegistro, nombreUsuario)
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuario
    WHERE NOT EXISTS (SELECT 1 FROM dbo.CostoMantenimiento cm WHERE cm.idOrden = ot.idOrden);

    INSERT INTO dbo.HistorialMantenimiento(idActivo, idOrden, idTipoMantenimiento, fechaIntervencion, resumenTrabajo, estadoResultante, costoTotal, idUsuarioRegistra)
    SELECT a.idActivo, ot.idOrden, tm.idTipoMantenimiento, v.fechaIntervencion, v.resumenTrabajo, v.estadoResultante, cm.costoTotal, u.idUsuario
    FROM (VALUES
        (N'ACT-009', N'OT-010', N'Correctivo', CONVERT(DATE,'2026-05-27'), N'Se corrigió fuga en boquilla de dosificación y se calibró el sistema de llenado.', N'Operativo', N'finanzas.costos'),
        (N'ACT-011', N'OT-012', N'Correctivo', CONVERT(DATE,'2026-05-29'), N'Se recuperó presión de compresor mediante cambio de filtro y limpieza de drenaje.', N'Operativo', N'finanzas.costos'),
        (N'ACT-015', N'OT-014', N'Correctivo', CONVERT(DATE,'2026-05-31'), N'Se reemplazaron rodillos y se corrigió alineación del transportador.', N'Operativo', N'finanzas.costos')
    ) AS v(codigoActivo, codigoOrden, nombreTipo, fechaIntervencion, resumenTrabajo, estadoResultante, nombreUsuario)
    INNER JOIN dbo.Activo a ON a.codigoActivo = v.codigoActivo
    INNER JOIN dbo.OrdenTrabajo ot ON ot.codigoOrden = v.codigoOrden
    INNER JOIN dbo.TipoMantenimiento tm ON tm.nombreTipo = v.nombreTipo
    INNER JOIN dbo.CostoMantenimiento cm ON cm.idOrden = ot.idOrden
    INNER JOIN dbo.Usuario u ON u.nombreUsuario = v.nombreUsuario
    WHERE NOT EXISTS (SELECT 1 FROM dbo.HistorialMantenimiento hm WHERE hm.idOrden = ot.idOrden);

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    DECLARE @MensajeErrorAmpliacion NVARCHAR(4000) = ERROR_MESSAGE();
    DECLARE @SeveridadErrorAmpliacion INT = ERROR_SEVERITY();
    DECLARE @EstadoErrorAmpliacion INT = ERROR_STATE();
    RAISERROR(@MensajeErrorAmpliacion, @SeveridadErrorAmpliacion, @EstadoErrorAmpliacion);
END CATCH;
GO

PRINT N'Validación de estructura y carga operativa...';
GO

SELECT DB_NAME() AS baseDatosActual;

SELECT name AS tabla, create_date AS fechaCreacion
FROM sys.tables
ORDER BY name;

SELECT
    (SELECT COUNT(*) FROM dbo.Activo) AS activos,
    (SELECT COUNT(*) FROM dbo.PlanMantenimiento) AS planesMantenimiento,
    (SELECT COUNT(*) FROM dbo.SolicitudMantenimiento) AS solicitudesMantenimiento,
    (SELECT COUNT(*) FROM dbo.OrdenTrabajo) AS ordenesTrabajo,
    (SELECT COUNT(*) FROM dbo.EjecucionOrden) AS ejecuciones,
    (SELECT COUNT(*) FROM dbo.Repuesto) AS repuestos,
    (SELECT COUNT(*) FROM dbo.MovimientoInventario) AS movimientosInventario,
    (SELECT COUNT(*) FROM dbo.CostoMantenimiento) AS costosMantenimiento;

SELECT
    fk.name AS relacion,
    OBJECT_NAME(fk.parent_object_id) AS tablaHija,
    OBJECT_NAME(fk.referenced_object_id) AS tablaPadre
FROM sys.foreign_keys fk
ORDER BY tablaHija, tablaPadre;

SELECT
    a.codigoActivo,
    a.nombreActivo,
    a.estadoActivo,
    u.nombreUbicacion,
    a.criticidad
FROM dbo.Activo a
INNER JOIN dbo.Ubicacion u ON u.idUbicacion = a.idUbicacion
ORDER BY a.codigoActivo;

SELECT
    ot.codigoOrden,
    ot.estadoOrden,
    tm.nombreTipo,
    p.nombrePrioridad,
    a.codigoActivo,
    a.nombreActivo,
    ot.fechaProgramada
FROM dbo.OrdenTrabajo ot
INNER JOIN dbo.Activo a ON a.idActivo = ot.idActivo
INNER JOIN dbo.TipoMantenimiento tm ON tm.idTipoMantenimiento = ot.idTipoMantenimiento
INNER JOIN dbo.Prioridad p ON p.idPrioridad = ot.idPrioridad
ORDER BY ot.fechaProgramada, ot.codigoOrden;
GO

PRINT N'Script finalizado correctamente.';
GO
