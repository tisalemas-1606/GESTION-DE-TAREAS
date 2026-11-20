CREATE DATABASE SeguimientoPedidos;
GO
USE SeguimientoPedidos;
GO

CREATE TABLE Clientes (
    IdCliente INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Telefono VARCHAR(15),
    Correo VARCHAR(100)
);
GO

CREATE TABLE Productos (
    IdProducto INT IDENTITY(1,1) PRIMARY KEY,
    Nombre VARCHAR(100) NOT NULL,
    Precio DECIMAL(10,2) NOT NULL CHECK (Precio >= 0),
    Stock INT NOT NULL CHECK (Stock >= 0)
);
GO

CREATE TABLE Pedidos (
    IdPedido INT IDENTITY(1,1) PRIMARY KEY,
    IdCliente INT NOT NULL,
    Fecha DATETIME NOT NULL DEFAULT GETDATE(),
    Estado VARCHAR(30) NOT NULL DEFAULT 'Pendiente',
    CONSTRAINT FK_Pedidos_Clientes FOREIGN KEY (IdCliente)
        REFERENCES Clientes(IdCliente)
);
GO

CREATE TABLE DetallePedidos (
    IdDetalle INT IDENTITY(1,1) PRIMARY KEY,
    IdPedido INT NOT NULL,
    IdProducto INT NOT NULL,
    Cantidad INT NOT NULL CHECK (Cantidad > 0),
    PrecioUnitario DECIMAL(10,2) NOT NULL CHECK (PrecioUnitario >= 0),
    CONSTRAINT FK_Detalle_Pedidos FOREIGN KEY (IdPedido)
        REFERENCES Pedidos(IdPedido) ON DELETE CASCADE,
    CONSTRAINT FK_Detalle_Productos FOREIGN KEY (IdProducto)
        REFERENCES Productos(IdProducto)
);
GO

CREATE PROCEDURE InsertarCliente
    @Nombre VARCHAR(100), @Telefono VARCHAR(15), @Correo VARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Clientes (Nombre, Telefono, Correo)
    VALUES (@Nombre, @Telefono, @Correo);
END;
GO

CREATE PROCEDURE SeleccionarClientes
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Clientes ORDER BY IdCliente;
END;
GO

CREATE PROCEDURE EliminarCliente @IdCliente INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Clientes WHERE IdCliente = @IdCliente;
END;
GO

CREATE PROCEDURE InsertarProducto
    @Nombre VARCHAR(100), @Precio DECIMAL(10,2), @Stock INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Productos (Nombre, Precio, Stock)
    VALUES (@Nombre, @Precio, @Stock);
END;
GO

CREATE PROCEDURE SeleccionarProductos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT * FROM Productos ORDER BY IdProducto;
END;
GO

CREATE PROCEDURE EliminarProducto @IdProducto INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Productos WHERE IdProducto = @IdProducto;
END;
GO

CREATE PROCEDURE InsertarPedido
    @IdCliente INT, @Estado VARCHAR(30) = 'Pendiente'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO Pedidos (IdCliente, Estado)
    VALUES (@IdCliente, @Estado);
    SELECT CAST(SCOPE_IDENTITY() AS INT) AS IdPedido;
END;
GO

CREATE PROCEDURE InsertarDetallePedido
    @IdPedido INT, @IdProducto INT, @Cantidad INT,
    @PrecioUnitario DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO DetallePedidos
        (IdPedido, IdProducto, Cantidad, PrecioUnitario)
    VALUES
        (@IdPedido, @IdProducto, @Cantidad, @PrecioUnitario);
END;
GO

CREATE PROCEDURE SeleccionarPedidos
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        P.IdPedido, C.Nombre AS Cliente, P.Fecha, P.Estado,
        PR.Nombre AS Producto, D.Cantidad, D.PrecioUnitario,
        D.Cantidad * D.PrecioUnitario AS Subtotal
    FROM Pedidos AS P
    INNER JOIN Clientes AS C ON C.IdCliente = P.IdCliente
    INNER JOIN DetallePedidos AS D ON D.IdPedido = P.IdPedido
    INNER JOIN Productos AS PR ON PR.IdProducto = D.IdProducto
    ORDER BY P.IdPedido, D.IdDetalle;
END;
GO

CREATE PROCEDURE EliminarPedido @IdPedido INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM Pedidos WHERE IdPedido = @IdPedido;
END;
GO

-- DATOS DE PRUEBA
EXEC InsertarCliente 'Carlos Mendoza', '0991234567', 'carlos@gmail.com';
EXEC InsertarCliente 'Maria Lopez', '0987654321', 'maria@gmail.com';

EXEC InsertarProducto 'Laptop', 650.00, 10;
EXEC InsertarProducto 'Mouse', 15.00, 30;
EXEC InsertarProducto 'Teclado', 25.00, 20;

EXEC InsertarPedido 1, 'Pendiente';
EXEC InsertarPedido 2, 'En proceso';

EXEC InsertarDetallePedido 1, 1, 1, 650.00;
EXEC InsertarDetallePedido 1, 2, 2, 15.00;
EXEC InsertarDetallePedido 2, 3, 1, 25.00;

-- CONSULTAS DE VERIFICACION
EXEC SeleccionarClientes;
EXEC SeleccionarProductos;
EXEC SeleccionarPedidos;

-- Para probar eliminacion, quite los comentarios y ejecute:
-- EXEC EliminarPedido 1;
-- EXEC EliminarCliente 2; -- Solo si no tiene pedidos asociados.
-- EXEC EliminarProducto 3; -- Solo si no esta asociado a un detalle.
