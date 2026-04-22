--🟢 Nivel 1: Inserción Básica e Integridad
--Basado en el fichero BBDD06-02-01

--1. Sintaxis Profesional: Inserta una nueva localidad llamada 'Huelva'. Asegúrate de especificar el nombre de la columna en la sentencia SQL para seguir las buenas prácticas.
INSERT INTO localidades (nombre)
VALUES ('Huelva');
--2. Manejo de Autoincrementales: Registra una nueva oficina en 'Almería' con el código OFI-04. No incluyas la columna id en la lista de columnas y deja que el sistema lo gestione.
INSERT INTO oficinas (codigo, ciudad)
VALUES ('OFI-04','Almería');
--3. Tipos de Datos y Comillas: Inserta un producto llamado 'Altavoces Bluetooth' con un precio de 55.50 y un stock de 10. Presta atención a qué valores requieren comillas y cuáles no.
INSERT INTO productos (nombre,precioActual,stock)
VALUES ('Altavoces Bluetooth',55.50,10);
--4. Uso de DEFAULT: Inserta un nuevo empleado con tus datos personales, pero no especifiques el campo telefono. Utiliza la palabra clave DEFAULT para que el sistema asigne el valor predefinido.
INSERT INTO empleados (nombre,apellido1,apellido2,email,telefono)
VALUES ('Raquel','Gonzalez','Carrillo','raquelgonzalezcarrillo@gmail.com',DEFAULT);
--5. Tipos Booleanos: Crea un cliente llamado 'Suministros Industriales S.A.' y marca el campo activo como 1 (True).
INSERT INTO clientes (nombre,activo)
VALUES ('Suministros Industriales S.A',1);
--6. Violación de Unicidad (UNIQUE): Intenta insertar una oficina con el código OFI-01 (ya existente en el script de repoblado). Anota el error que devuelve MySQL.
INSERT INTO oficinas(codigo)
VALUES ('OFI-04'); 
'#1364 - Field 'ciudad' doesnt have a default value ;'


--7. Integridad Referencial (FK): Intenta insertar una dirección vinculada al id_cliente = 999. Explica por qué el motor de la base de datos bloquea esta operación.
INSERT INTO direcciones (idCliente)
VALUES (999);
'La FK  referencia a la PK de la tabla clientes y en clientes no existe ningun registro con el id 999';

--🟡 Nivel 2: Eficiencia e Inserción Múltiple
--Basado en el fichero BBDD06-02-02

--8. Batch de Localidades: Inserta en una sola sentencia SQL tres nuevas localidades: 'Granada', 'Córdoba' y 'Jaén'.
INSERT INTO localidades (nombre)
VALUES ('Granada'),
('Córdoba'),('Jaén');
--9. Carga de Catálogo: Registra de forma masiva (en una sola sentencia) cuatro productos de papelería: 'Papel A4', 'Bolígrafo Azul', 'Grapadora' y 'Archivador'. Asigna precios variados y usa DEFAULT para el stock.
INSERT INTO productos (nombre,precioActual,stock)
VALUES ('Papel A4',223.45,DEFAULT),('Bolígrafo Azul',1234.45,DEFAULT),('Grapadora',23.3,DEFAULT),('Archivador',12.34,DEFAULT);
--10. Oficinas en Bloque: La empresa abre dos sedes en Algeciras. Inserta en una sola consulta las oficinas con códigos OFI-AL1 y OFI-AL2.
INSERT INTO oficinas (codigo, ciudad)
VALUES ('OFI-AL1','Algeciras'),('OFI-AL2','Algeciras');
--11. El Riesgo del "Todo o Nada": Intenta una inserción múltiple de 3 empleados donde el segundo tenga un email duplicado. Comprueba si se ha llegado a insertar el primer registro o si la sentencia ha fallado por completo.
INSERT INTO empleados (nombre, apellido1, email) VALUES 
('Pedro', 'Pérez', 'pedro.perez@nexus.com'),     
('Luis', 'López', 'raquelgonzalezcarrillo@gmail.com'),   -- Email ya existente      
('Marta', 'Mera', 'marta.mera@nexus.com');
'#1062 - Entrada duplicada 'raquelgonzalezcarrillo@gmail.com' para la clave 'email'';

--12. Direcciones Múltiples: Inserta en una única sentencia 3 direcciones diferentes para el Cliente 1 ('Empresa A'), variando la calle y la localidad en cada una.
INSERT INTO direcciones (direccion,cp,idCliente,idLocalidad)
VALUES ('Calle 12',11220,1,1),('Calle 13',11322,1,2),('Calle 34 B',32222,1,3);
--🟠 Nivel 3: Lógica de Negocio y Relaciones
--Práctica de dependencias entre tablas

--13. Historial Laboral: Asigna a la empleada 'Gema Díaz' (ID 1) a la oficina 'OFI-02' con fecha de inicio de hoy y la fecha de fin como NULL.
INSERT INTO empleadosoficinas (idEmpleado, idOficina, fechaInicio, fechaFin)
VALUES (1,2,CURDATE(),NULL);

--14. Registro de Pedido: Crea un pedido para el Cliente 2 ('Empresa B'). El num_pedido debe ser el 101. Asocia al empleado 2 y usa las direcciones de facturación y entrega configuradas para dicho cliente.
INSERT INTO pedidos (idCliente, numPedido, idEmpleado, idDireccionFacturacion, idDireccionEntrega)
VALUES (2,101,2,3,4);
--15. Líneas de Detalle: Para el pedido anterior (ID 101), inserta dos registros en detalles_pedidos: 5 unidades del producto 1 y 1 unidad del producto 4.
INSERT INTO detallespedidos (idPedido, idProducto, cantidad)
VALUES (1001,1,5),(1001,4,1);
--16. Logística de Entrega: Registra una nueva entrega vinculada al pedido 101 con destino a la Oficina 1.
INSERT INTO entregas (idPedido,idOficinaEntrega)
VALUES (1001,1);
--17. Cierre de Proceso: Inserta en la tabla entrega_productos los dos productos definidos en el ejercicio 15, asociándolos a la entrega creada en el ejercicio 16.
INSERT INTO entregasproductos (idEntrega, idProducto)
VALUES (1001,1), (1001,4);

--🔴 Nivel 4: Inserción desde Consulta (Transformación)
--Basado en el fichero BBDD06-02-03

--18. Auditoría Automática: Inserta en la tabla auditoria_sistema un registro por cada producto que tenga un stock inferior a 25 unidades. La columna accion debe seguir el formato: "REVISAR STOCK: [nombre_producto]".
INSERT INTO auditoriassistemas (usuario, fechaHora, tablaAfectada, accion)
SELECT 'usuario', NOW(),'productos', CONCAT_WS('','REVISAR STOCK',p.nombre)
FROM productos AS p 
WHERE p.stock < 25;

--19. Migración Selectiva: (Simulación) Inserta en una tabla llamada direcciones_andalucia todas las direcciones cuyo id_localidad corresponda a Algeciras, Sevilla o Granada utilizando INSERT SELECT.
INSERT INTO direcciones_andalucia (idLocalidad)
SELECT id
FROM direcciones AS d
	INNER JOIN localidades as l ON l.id = d.idLocalidad
WHERE l.nombre IN ('Algeciras','Sevilla','Granada');
--20. Generación de Pagos: Para todos los pedidos realizados en el mes de enero de 2025, genera un registro automático en la tabla pagos por un importe de 50.00€ con la fecha actual.
INSERT INTO pagos (cantidad, fecha, idPedido)
SELECT 50.00, NOW(), pe.id
FROM pedidos as pe
WHERE pe.fecha >= '2025-01-01' and pe.fecha < '2025-02-01';
--21. Snapshot de Precios: Crea una tabla de histórico e inserta en ella el id_producto, el precio_actual y la fecha de hoy para todos los productos de la base de datos Nexus.
CREATE TABLE historico (
	idProducto INT NOT NULL,
    precioActual DECIMAL(10,2) NOT NULL,
    fecha DATE, 
    PRIMARY KEY (idProducto, precioActual,fecha),
    FOREIGN KEY idProducto REFERENCES id(productos))ENGINE = InnoDB;
    
INSERT INTO historico (idProducto, precioActual, fecha) 
SELECT id, precioActual, CURDATE()
FROM productos;
--22. Resumen de Actividad (Final Boss): Inserta en la tabla de auditoría un resumen que diga: "El empleado [nombre] ha gestionado [X] pedidos". Deberás realizar un INSERT SELECT que agrupe los pedidos por empleado y cuente sus registros totales.
INSERT INTO `auditoriasistema` (usuario, tablaAfectada, accion)
SELECT 
    'Sistema', 
    'pedidos', 
    CONCAT_WS('El empleado ', e.nombre, ' ', e.apellido1, ' ha gestionado ', COUNT(p.id), ' pedidos')
FROM empleados AS e
INNER JOIN pedidos AS p ON e.id = p.idEmpleado
GROUP BY e.id, e.nombre, e.apellido1;