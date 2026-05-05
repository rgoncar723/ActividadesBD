/*
Inserta un nuevo empleado llamado "Marta Sánchez" con email marta.sanchez@nexus.com. 
Acto seguido, asígnala a la oficina con código 'OFI-01'.
*/
INSERT INTO empleados (nombre, apellido1, email)
VALUES ('Marta','Sanchez','marta.sanchez@nexus.com');

INSERT INTO empleadosoficinas (idEmpleado, idOficina, fechaInicio)
VALUES((SELECT e.id 
        FROM empleados AS e  
        WHERE e.email = 'marta.sanchez@nexus.com'),(SELECT o.id 
                                                    FROM oficinas AS o 
                                                    WHERE o.codigo ='OFI-01'),CURDATE());

/*
Sube el precio un 10% a todos los productos que no hayan sido vendidos nunca 
(utiliza una subconsulta con NOT IN o NOT EXISTS).
*/
START TRANSACTION;
SELECT p1.*
FROM productos AS p1
WHERE p1.id NOT IN (SELECT dp.idProducto
                 FROM detallespedidos AS dp 
                 WHERE p1.id = dp.idProducto);
                 
SAVEPOINT consulta_de_datos;

UPDATE productos
SET precioActual = precioActual * 1.10
WHERE id NOT IN (SELECT dp.idProducto
                 FROM detallespedidos AS dp 
                 WHERE id = dp.idProducto);
                 
SAVEPOINT actualizacion_datos;                 
                 
COMMIT;



/*
La oficina 'OFI-02' va a cerrar temporalmente.
 Mueve a todos los empleados que trabajan en ella a la oficina 'OFI-01'.
*/
START TRANSACTION;
SELECT eo.*
FROM empleadosoficinas AS eo 
WHERE eo.idOficina = 2;

SAVEPOINT consulta_datos;

UPDATE empleadosoficinas
SET idOficina = (SELECT id 
                 FROM oficinas
                 WHERE codigo = 'OFI-01')
WHERE idOficina = (SELECT id 
                 FROM oficinas
                 WHERE codigo = 'OFI-02'); 
                 
SAVEPOINT actualizacion_datos;

COMMIT;
/*
Actualiza la dirección de entrega de todos los clientes de 'Barcelona' 
para que su codigoPostal sea '08001'. 
*/
UPDATE direcciones d
	INNER JOIN clientes AS c ON c.idDireccionEntrega = d.id
	INNER JOIN localidades as l ON l.id = d.idLocalidad
SET d.cp = '08001'
WHERE l.nombre = 'Barcelona';
/*
Borra de la tabla clientes a todos aquellos que no tengan ningún pedido registrado.
*/
DELETE c 
FROM clientes c 
LEFT JOIN pedidos AS p ON p.idCliente = c.id
WHERE p.idCliente IS NULL;
-- Examen de base de datos
/*El departamento de marketing quiere regalar un "Ratón Básico" de 10.00€ con
un stock promocional de 100 unidades. Incorpora este producto al catálogo asociándolo a la
categoría 'Periféricos' de forma dinámica (sin escribir manualmente el identificador numérico de la
categoría).
*/
INSERT INTO productos (nombre, precioActual, stock, categoría)
VALUES ('Ratón Básico', 10.00,100,(SELECT c.id
FROM categorias AS c 
WHERE c.nombre= 'Perifericos'));
/*
Debido a una crisis de semiconductores, necesitamos incrementar en un
20% el precio de todos los artículos que pertenezcan a categorías cuyo stock global (la suma de las
unidades de todos los productos de dicha categoría) sea inferior a 20 unidades.
*/
UPDATE productos
SET precioActual = precioActual *1.20;
WHERE categoría IN (SELECT categoría
        FROM productos
        GROUP BY categoría
        HAVING SUM(STOCK)<20);
/*
El cliente 'Carlos Martín' (cmartin@email.com) ha
ejercido su derecho al olvido (RGPD) y exige su baja inmediata. Este cliente sí tiene pedidos
registrados en el sistema. Diseña el bloque de sentencias que, en este mismo instante, copie sus
datos a la tabla historico_clientes (registrando la hora actual) y proceda a eliminar todo su rastro de la
base de datos activa.
*/
INSERT INTO historico_clientes (id,nombre,apellido,email,fechaInsercion)
SELECT id,nombre,apellido,email, CURDATE()
FROM clientes AS c
WHERE c.email = 'cmartin@email.com'

DELETE FROM incluir
WHERE pedido in (SELECT id 
                 FROM pedidos
                 WHERE cliente IN (SELECT id 
                                   FROM clientes
                                   AND email = 'cmartin@email.com'));

DELETE FROM pedidos
WHERE cliente IN (SELECT id
                  FROM clientes
                  AND email = 'cmartin@email.com'); 


DELETE FROM clientes
WHERE nombre = 'Carlos'
AND apellido = 'Martín'
AND email = 'cmartinn@email.com';
/*
Para el resto de los usuarios, la
aplicación web hace un "borrado lógico" anotando el día en su campo fechaBaja. Como
administrador, diseña el script SQL que se ejecutará de madrugada por lotes (batch) para hacer la
limpieza física como un bloque indivisible (si falla, no se guarda nada), siguiendo este orden:

1. Fase Anomalías: Localiza los clientes cuya fechaBaja sea estrictamente anterior al día de
ayer. Registra la anomalía en incidencias (anotando tabla, ID, fecha original y momento
actual), cópialos a historico_clientes y bórralos físicamente de la tabla principal.

2. Fase Normalidad: Localiza los clientes cuya fechaBaja sea exactamente el día de ayer.
Cópialos a historico_clientes y bórralos físicamente.
*/

-- Fase Anomalías:

START TRANSACTION

INSERT INTO incidencias (tabla, registro, fechaOriginal,fechaPasoDefinitiva) 
SELECT 'clientes',id, fechaBaja, CURDATE()
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT insercion_de_datos;

INSERT INTO historico_clientes (id, nombre, apellido, email, fechaInsercion) 
SELECT c.id, c.nombre, c.apellido, c.email, c.fechaBaja
FROM clientes AS c
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT insercion_de_datos_clientes;

DELETE FROM incluir
WHERE pedido IN (SELECT c.id
FROM clientes AS c
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY));

SAVEPOINT borrado_de_datos_incluir;

DELETE FROM pedidos 
WHERE cliente IN (SELECT c.id
FROM clientes AS c
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY);)

SAVEPOINT borrado_de_datos_pedidos;

DELETE FROM clientes
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT borrado_de_datos_clientes;

COMMIT;




-- Fase Normalidad: 

START TRANSACTION

INSERT INTO incidencias (tabla, registro, fechaOriginal,fechaPasoDefinitiva) 
SELECT 'clientes',id, fechaBaja, CURDATE()
WHERE fechaBaja < DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT insercion_de_datos;

INSERT INTO historico_clientes (id, nombre, apellido, email, fechaInsercion) 
SELECT c.id, c.nombre, c.apellido, c.email, c.fechaBaja
FROM clientes AS c
WHERE fechaBaja = DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT insercion_de_datos_clientes;

DELETE FROM incluir
WHERE pedido IN (SELECT c.id
FROM clientes AS c
WHERE fechaBaja = DATE_SUB(CURDATE(), INTERVAL 1 DAY));

SAVEPOINT borrado_de_datos_incluir;

DELETE FROM pedidos 
WHERE cliente IN (SELECT c.id
FROM clientes AS c
WHERE fechaBaja = DATE_SUB(CURDATE(), INTERVAL 1 DAY);)

SAVEPOINT borrado_de_datos_pedidos;

DELETE FROM clientes
WHERE fechaBaja = DATE_SUB(CURDATE(), INTERVAL 1 DAY);

SAVEPOINT borrado_de_datos_clientes;

COMMIT;


