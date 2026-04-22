-- 🟢 Nivel 1: Actualización Básica y Cálculos
-- Basado en el fichero BBDD06-03-01

-- 1. Corrección de Datos: El empleado con id = 1 ha actualizado sus apellidos. Cambia su apellido1 a 'Díaz-Valerio'.
UPDATE empleados
SET apellido1 = 'Díaz-Valerio'
WHERE id = 1;
-- 2. Inflación de Catálogo: Debido al aumento de costes, incrementa el precioActual de todos los productos en un 5%.
UPDATE productos
SET precioActual = precioActual * 1.05;

-- 3. Normalización de Emails: Actualiza la tabla empleados para asegurar que todos los correos electrónicos estén en minúsculas utilizando la función LOWER().
update empleados
set email = LOWER(email);
-- 4. Actualización Múltiple: Modifica el producto con id = 2. Cambia su nombre a 'Ratón Óptico Pro' y aumenta su stock en 50 unidades en una sola sentencia SQL.
UPDATE productos
SET 
nombre = 'Ratón Óptico Pro',
stock = stock + 50
WHERE id = 2;
-- 5. Uso de Operadores: Actualiza la tabla productos para que el precioActual se incremente en 2.00€ fijos a modo de gastos de gestión para todos los registros.
UPDATE productos
SET  precioActual = precioActual + 2;
-- 🟡 Nivel 2: Filtros Avanzados (WHERE)
-- Basado en el fichero BBDD06-03-02

-- 6. Promoción por ID (IN): Los productos con id 1, 3 y 5 están en promoción. Reduce su precioActual un 15% utilizando la cláusula IN.
UPDATE productos
SET precioActual = precioActual * 0.85
WHERE id IN (1,3,5);
-- 7. Ajuste de Stock (BETWEEN): Incrementa en 10 unidades el stock de todos los productos cuyo precioActual esté entre 20.00€ y 100.00€.
UPDATE productos
SET stock = stock + 10
WHERE precioActual BETWEEN 20 AND 100;
-- 8. Búsqueda de Patrones (LIKE): Localiza las direcciones que contienen la palabra 'Calle' y actualízalas para que utilicen la abreviatura 'C/' mediante la función REPLACE().
    UPDATE direcciones
    SET direccion = REPLACE(direccion, 'Calle', 'C/')
    WHERE direccion LIKE '%Calle%';
-- 9. Gestión de Nulos: En la tabla de relación empleadosOficinas, busca los registros donde fechaFin sea NULL y asígnales la fecha '2026-12-31'.
UPDATE empleadosoficinas
SET fechaFin = '2026-12-31'
WHERE fechaFin IS NULL;
-- 10. Control de Impacto (LIMIT): (Solo MySQL) Ordena los productos por stock de forma ascendente y actualiza los 3 productos con menos existencias duplicando su precio.
UPDATE productos
SET precioActual = precioActual * 2
ORDER BY stock ASC
LIMIT 3;
-- 🟠 Nivel 3: Lógica de Negocio y Relaciones
-- Práctica de dependencias entre tablas

-- 11. Sincronización de Precios: Actualiza el precioUnidad en la tabla detallesPedidos para que coincida con el precioActual de la tabla productos, pero solo para el pedido con id = 50.
UPDATE detallespedidos AS d 
INNER JOIN productos AS p ON d.idProducto = p.id
SET precioUnidad = p.precioActual
WHERE d.idPedido = 50;
-- 12. Unificación de Direcciones: El Cliente 1 ha solicitado que todos sus pedidos se envíen a su dirección de facturación. Actualiza idDireccionEntrega para que sea igual a idDireccionFacturacion en todos los pedidos del Cliente 1.
UPDATE pedidos
SET idDireccionEntrega = idDireccionFacturacion
WHERE idCliente = 1;
-- 13. Reactivación de Clientes: Cambia el estado de los clientes a activo = 1 si han realizado algún pedido con fecha posterior al 1 de marzo de 2025.
UPDATE clientes AS c 
SET c.activo = 1
WHERE EXISTS (SELECT 1
              FROM pedidos AS p 
              WHERE p.idCliente = c.id AND  
              p.fecha >= '2025-03-01 00:00:00');
-- 14. Gestión Logística: Actualiza la fechaEntrega en la tabla entregas sumándole 2 días a todos los envíos que tengan como destino la 'Oficina 3' (usa su idOficinaEntrega).
UPDATE entregas AS e 
INNER JOIN oficinas AS o ON e.idOficinaEntrega = o.id
SET e.fechaEntrega = e.fechaEntrega + INTERVAL 2 DAY 
WHERE o.id = 3;
-- 🔴 Nivel 4: Subconsultas y JOINs
-- Basado en el fichero BBDD06-03-03

-- 15. Ajuste de Precios por Sede: Incrementa el precioActual de los productos en un 10% para todos aquellos artículos que hayan sido distribuidos o entregados a través de la oficina de 'Algeciras'.
UPDATE productos AS pr 
INNER JOIN entregasproductos AS ep ON pr.id = ep.idProducto
INNER JOIN entregas AS e ON ep.idEntrega = e.id
INNER JOIN oficinas AS o ON o.id = e.idOficinaEntrega
SET pr.precioActual = pr.precioActual * 1.10
WHERE o.ciudad = 'Algeciras';
-- 16. Clientes Inactivos (NOT EXISTS): Marca como activo = 0 a todos los clientes que no tengan ningún registro en la tabla pedidos utilizando una subconsulta correlacionada.
UPDATE clientes AS c 
SET c.activo = 0
WHERE NOT EXISTS (
    SELECT 1
    FROM pedidos AS p
    WHERE p.idCliente = c.id);
-- 17. Evitar el Error 1093: Intenta poner a 0 el stock del producto más caro del catálogo. Utiliza la técnica de la tabla temporal (AS temporal) para evitar que MySQL bloquee la tabla al actualizar y consultar simultáneamente.
UPDATE productos 
SET stock = 0
WHERE precioActual = (
    SELECT max_precio 
    FROM (
        SELECT MAX(precioActual) AS max_precio 
        FROM productos
    ) AS temp
);
-- 18. Actualización con JOIN: Incrementa un 20% el precioUnidad de todos los registros de detallesPedidos que fueron gestionados por el empleado con id = 1 ('Gema Díaz'). Utiliza la sintaxis UPDATE ... INNER JOIN.
UPDATE detallespedidos AS dp 
INNER JOIN pedidos AS pe ON dp.idPedido = pe.id
SET dp.precioUnidad = dp.precioUnidad * 1.20
WHERE pe.idEmpleado=1;
-- 19. Auditoría de Sistema: Actualiza la columna accion de la tabla auditoriasSistema añadiendo el texto '[PROCESADO]' al final de los registros que tengan más de 10 días de antigüedad.
UPDATE auditoriassistemas
SET accion = CONCAT_WS(accion, '[PROCESADO]')
WHERE DATEDIFF(CURDATE(),fechaHora) > 10;
-- 20. Stock Dinámico (Final Boss): Actualiza el stock de los productos restándole la cantidad total que ha sido vendida en todos los pedidos confirmados.
UPDATE productos AS pr 
SET pr.stock = pr.stock - IFNULL((
    SELECT SUM(dp.cantidad) 
    FROM detallespedidos AS dp 
    WHERE dp.idProducto = pr.id
), 0);
