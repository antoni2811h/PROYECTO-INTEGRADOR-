
CREATE DATABASE Farmacia;

USE Farmacia;



CREATE TABLE Categorias (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL UNIQUE -- La caterogia del producto 
);

CREATE TABLE Proveedores (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Telefono VARCHAR(20)NOT NULL ,
    CorreoElectronico VARCHAR(100),
    Direccion VARCHAR(50)
);

CREATE TABLE Usuarios (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(50) NOT NULL,
    Rol VARCHAR(20) NOT NULL CHECK (Rol IN ('administrador', 'empleado','cliente')), 
    NombreUsuario VARCHAR(50) NOT NULL UNIQUE,
    Contraseña VARCHAR(50) NOT NULL 
);


CREATE TABLE Productos (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    NombreComercial VARCHAR(50) NOT NULL,
    PrincipioActivo VARCHAR(50) NOT NULL,
    Presentacion VARCHAR(20) NOT NULL, -- , tabletas, jarabe
    Concentracion VARCHAR(20) NOT NULL, -- ., 500mg
    Laboratorio VARCHAR(50) NOT NULL,
    CategoriaID INT NOT NULL,
    PrecioVenta DECIMAL(10,2) NOT NULL CHECK (PrecioVenta > 0),
    StockActual INT NOT NULL DEFAULT 0 CHECK (StockActual >= 0),
    StockMinimo INT NOT NULL DEFAULT 0 CHECK (StockMinimo >= 0),
    -- Restricción UNIQUE para evitar duplicados (nombre + presentación + concentración + laboratorio)
    CONSTRAINT UK_Productos_Duplicados UNIQUE (NombreComercial, Presentacion, Concentracion, Laboratorio),
    FOREIGN KEY (CategoriaID) REFERENCES Categorias(ID) ON DELETE NO ACTION
);


CREATE TABLE Lotes (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    ProductoID INT NOT NULL,
    NumeroLote VARCHAR(50) NOT NULL,
    FechaCaducidad DATE NOT NULL CHECK (FechaCaducidad > GETDATE()), -- No permitir lotes ya vencidos al insertar
    CantidadDisponible INT NOT NULL DEFAULT 0 CHECK (CantidadDisponible >= 0),
    -- UNIQUE por producto y número de lote para evitar duplicados
    CONSTRAINT UK_Lotes_ProductoNumero UNIQUE (ProductoID, NumeroLote),
    FOREIGN KEY (ProductoID) REFERENCES Productos(ID) ON DELETE NO ACTION 
);


CREATE TABLE EntradasInventario (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    ProductoID INT NOT NULL,
    ProveedorID INT NOT NULL,
    UsuarioID INT NOT NULL,
    FechaEntrada DATETIME2 DEFAULT GETDATE(),
    CantidadIngresada INT NOT NULL CHECK (CantidadIngresada > 0),
    NumeroLote NVARCHAR(50) NOT NULL,
    FechaCaducidad DATE NOT NULL,
    FOREIGN KEY (ProductoID) REFERENCES Productos(ID) ON DELETE NO ACTION,
    FOREIGN KEY (ProveedorID) REFERENCES Proveedores(ID) ON DELETE NO ACTION,
    FOREIGN KEY (UsuarioID) REFERENCES Usuarios(ID) ON DELETE NO ACTION
);


CREATE TABLE Ventas (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    UsuarioID INT NOT NULL,
    FechaHora DATETIME2 DEFAULT GETDATE(),
    Total DECIMAL(10,2) NOT NULL CHECK (Total >= 0),
    FOREIGN KEY (UsuarioID) REFERENCES Usuarios(ID) ON DELETE NO ACTION
);


CREATE TABLE DetalleVenta (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    VentaID INT NOT NULL,
    ProductoID INT NOT NULL,
    LoteID INT NOT NULL,
    CantidadVendida INT NOT NULL CHECK (CantidadVendida > 0),
    PrecioUnitario DECIMAL(10,2) NOT NULL CHECK (PrecioUnitario > 0),
    FOREIGN KEY (VentaID) REFERENCES Ventas(ID) ON DELETE CASCADE,
    FOREIGN KEY (ProductoID) REFERENCES Productos(ID) ON DELETE NO ACTION,
    FOREIGN KEY (LoteID) REFERENCES Lotes(ID) ON DELETE NO ACTION
);


CREATE TABLE HistorialMovimientos (
    ID INT IDENTITY(1,1) PRIMARY KEY,
    TipoMovimiento VARCHAR(20) NOT NULL CHECK (TipoMovimiento IN ('entrada', 'salida', 'edicion')), -- Tipos permitidos
    FechaHora DATETIME2 DEFAULT GETDATE(),
    UsuarioID INT NOT NULL,
    ProductoID INT NOT NULL,
    Cantidad INT NOT NULL, -- Puede ser positiva o negativa según tipo
    Descripcion VARCHAR(500), -- Motivo o descripción
    FOREIGN KEY (UsuarioID) REFERENCES Usuarios(ID) ON DELETE NO ACTION,
    FOREIGN KEY (ProductoID) REFERENCES Productos(ID) ON DELETE NO ACTION
);

