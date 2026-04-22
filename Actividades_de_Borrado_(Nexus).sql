-- 🟢 Nivel 1: Borrado Básico y Vaciado
-- Basado en el fichero BBDD06-04-01

-- 1. Borrado por ID: Elimina de la tabla productos el registro con id = 5.
DELETE FROM productos
WHERE id = 5
LIMIT 1;
-- 2. Limpieza de Auditoría: La tabla auditoria-sistema está creciendo demasiado. Utiliza TRUNCATE para vaciarla completamente y explica qué ocurre con el contador del campo id tras ejecutarlo.
TRUNCATE TABLE auditoriassistemas;
-- 3. Borrado con Filtro Simple: Elimina todos los registros de la tabla localidades cuyo nombre sea 'Madrid'.
DELETE FROM localidades
WHERE nombre = 'Madrid';
-- 4. Diferencia Técnica: Explica por qué es más peligroso ejecutar un DELETE FROM clientes; (sin WHERE) que un TRUNCATE TABLE clientes; a nivel de registros de log y recuperación de datos.

-- 🟡 Nivel 2: Filtros Avanzados y Rangos
-- Basado en el fichero BBDD06-04-02

-- 5. Borrado por Rango: Elimina de la tabla pagos todos los registros realizados entre el '2025-01-01' y el '2025-01-15'.
DELETE FROM pagos
WHERE fecha BETWEEN '2025-01-01' AND '2025-01-15';
-- 6. Uso de Listas (IN): Elimina los productos cuyos id sean 2, 4 y 6 en una sola sentencia SQL.
DELETE FROM productos
WHERE id IN (2,4,6);
-- 7. Pattern Matching: Elimina de la tabla direcciones todos los registros cuyo código postal (cp) comience por '28'.
DELETE FROM direcciones
WHERE cp LIKE '28%';
-- 8. Limpieza de Historiales: Elimina de la relación empleados-oficinas aquellos registros que tengan una fechaFin anterior al año 2024.
DELETE FROM empleadosoficinas
WHERE fechaFin < '2024-12-31';
-- 🟠 Nivel 3: Integridad y Borrado Lógico
-- Estrategias defensivas de Nexus

-- 9. Error de Clave Ajena (FK): Intenta eliminar el cliente con id = 1. Documenta el error de restricción de integridad debido a que tiene pedidos asociados.

-- 10. Borrado Lógico (Soft Delete): En lugar de eliminar físicamente al Cliente 2, realiza un "borrado lógico" cambiando su estado a activo = 0. ¿Por qué es esta la opción preferida en los ERPs profesionales?

-- 11. Limpieza de Stock: Elimina los productos que tengan un stock = 0 y cuyo precioActual sea inferior a 10.00€.
DELETE FROM productos
WHERE stock = 0 AND precioActual < 100.00;
-- 12. Desasignación de Direcciones: Busca en la tabla clientes aquellos que tengan el idDireccionEntrega como NULL y elimina sus registros en la tabla direcciones (si existen).

DELETE FROM direcciones
WHERE idDireccionEntrega IS NULL;

DELETE FROM clientes
WHERE idDireccionEntrega IS NULL;

-- 🔴 Nivel 4: JOINs e Historización
-- Basado en el fichero BBDD06-04-03

-- 13. Borrado con JOIN (MySQL): Elimina todos los registros de la relación detalles-pedidos que pertenezcan a pedidos realizados por el Cliente 3.
DELETE d
FROM detallespedidos AS d
INNER JOIN pedidos AS pe ON d.idPedido = pe.id
WHERE pe.idCliente = 3;
-- 14. Historización de Pedidos (Paso 1): Antes de borrar, copia todos los registros de la tabla pedidos del año 2024 a una tabla llamada historico-pedidos (supón que la tabla ya existe con la misma estructura).
INSERT INTO historico_pedidos
SELECT *
FROM pedidos
WHERE fecha BETWEEN '2024-01-01 00:00:00' AND '2024-12-31 23:59:59' ;

-- 15. Historización de Pedidos (Paso 2): Tras asegurar la copia en el ejercicio anterior, elimina físicamente los pedidos de 2024 de la tabla original.
DELETE FROM detallesPedido
WHERE idPedido in (SELECT id 
    FROM pedidos 
        WHERE fecha  BETWEEN '2024-01-01 00:00:00' AND '2024-12-31 23:59:59');

DELETE FROM pedidos
WHERE fecha BETWEEN '2024-01-01 00:00:00' AND '2024-12-31 23:59:59';
-- 16. Borrado Selectivo por Ciudad: Elimina a los empleados que trabajen en la oficina de 'Barcelona' utilizando un DELETE con INNER JOIN entre empleados, empleados-oficinas y oficinas.

DELETE e, eo
FROM empleados AS e
INNER JOIN `empleados-oficinas` AS eo ON e.id = eo.idEmpleado
INNER JOIN oficinas AS o ON eo.idOficina = o.id
WHERE o.ciudad = 'Barcelona';
-- 17. Limpieza de Productos sin Venta: Elimina de la tabla productos aquellos que no existan en la tabla detalles-pedidos utilizando una subconsulta con NOT IN.
DELETE  FROM productos 
WHERE id NOT IN (
    SELECT idProducto 
    FROM detallespedido)
-- 18. Final Boss (Limpieza en Cascada): Elimina la oficina 'OFI-03'. Si el sistema da error por relaciones en empleados-oficinas, elimina primero las relaciones y luego la entidad principal.
DELETE o, eo
FROM oficinas AS o 
LEFT JOIN empleadosoficinas AS eo ON o.id = eo.idOficina
WHERE o.codigo = 'OFI-03';
