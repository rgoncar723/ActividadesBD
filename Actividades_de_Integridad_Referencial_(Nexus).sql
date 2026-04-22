-- 🟢 Nivel 1: Restricciones de Integridad
-- Basado en el fichero BBDD06-05-01

-- 1. Intento de Borrado (RESTRICT): Intenta eliminar la localidad con id = 1 (Algeciras). Explica por qué el sistema impide la operación basándote en la tabla direcciones.
'El sistema impide la operación debido a una restricción de Clave Ajena (Foreign Key) con la tabla direcciones.

El motivo: En tu base de datos, la tabla direcciones tiene una columna idLocalidad que apunta a localidades(id).

La lógica: Si borraras Algeciras (id=1),
todas las direcciones que pertenecen a esa ciudad se quedarían apuntando a "la nada".
Como la relación está configurada por defecto como RESTRICT (o NO ACTION), 
MySQL bloquea el borrado para evitar que existan direcciones "huérfanas".'
-- 2. Modificación Impedida: Intenta cambiar el id de la oficina 'OFI-01' por id = 99. ¿Qué error devuelve MySQL al existir empleados vinculados en la relación empleadosoficinas?
'Intentar cambiar un ID (la Clave Primaria) es una operación muy delicada.
Al existir registros en la tabla intermedia `empleados-oficinas` 
que están vinculados al ID original de la oficina (por ejemplo, el ID 1),
el sistema no te permite cambiar ese 1 por un 99
porque se rompería el vínculo de los empleados con su oficina actual.'
-- 3. Huérfanos Inexistentes: Intenta insertar un registro en la tabla pagos asignándole un idPedido que no exista en la tabla pedidos. Documenta la infracción de clave ajena.
'Este es el caso contrario a los anteriores. 
Aquí no estamos intentando borrar algo que tiene hijos, 
sino intentando crear un hijo que no tiene padre.

Infracción: Violación de la restricción de Clave Ajena (Parent Key not found).

Consecuencia: MySQL comprueba la tabla pedidos buscando el ID 5000.
Al no encontrarlo, rechaza el INSERT. 
Esto garantiza que nunca se registre
un pago de un pedido que no existe realmente en el sistema.'
-- 🟡 Nivel 2: Acciones en Cascada (CASCADE)
-- Basado en el fichero BBDD06-05-02

-- 4. Borrado en Cascada: Configura (mediante ALTER TABLE) la relación entre pedidos y detallesPedidos para que sea ON DELETE CASCADE. A continuación, borra el pedido con id = 1 y comprueba qué ha pasado con sus líneas de detalle.
ALTER TABLE pedidos
DROP FOREIGN KEY fk_detalles_pedidos_pedidos;

ALTER TABLE pedidos
ADD CONSTRAINT fk_detalles_pedidos_pedidos FOREIGN KEY idPedido REFERENCES id(pedidos) ON DELETE CASCADE;

DELETE FROM pedidos
WHERE id = 1;
-- 5. Actualización en Cascada: Modifica la clave ajena en la tabla direcciones para que sea ON UPDATE CASCADE respecto a clientes. Cambia el id de un cliente y verifica si el cambio se ha propagado automáticamente a sus direcciones.
ALTER TABLE direcciones 
DROP FOREIGN KEY fk_direcciones_clientes;


ALTER TABLE direcciones
ADD CONSTRAINT fk_direcciones_clientes
FOREIGN KEY (idCliente) REFERENCES clientes(id)
ON UPDATE CASCADE;

UPDATE clientes 
SET id = 999 
WHERE id = 1;
-- 🟠 Nivel 3: Gestión de Nulos (SET NULL)
-- Basado en el fichero BBDD06-05-02

-- 6. Desvinculación por Nulidad: En la tabla clientes, el campo idDireccionEntrega puede ser nulo. Configura la relación para que sea ON DELETE SET NULL. Borra una dirección que esté siendo usada como entrega y comprueba si el cliente ahora tiene ese campo a NULL.

ALTER TABLE clientes 
DROP FOREIGN KEY fk_clientes_direcciones_entrega;


ALTER TABLE clientes
ADD CONSTRAINT fk_clientes_direcciones_entrega
FOREIGN KEY (idDireccionEntrega) REFERENCES direcciones(id)
ON DELETE SET NULL;
-- 7. Empleados sin Oficina: Si un empleado deja de pertenecer a una oficina porque esta se elimina de la tabla oficinas, queremos que el registro en empleadosOficinas mantenga al empleado pero con la oficina a NULL. ¿Es esto posible según la definición de tu clave primaria compuesta? Justifica la respuesta.
'En una tabla de relación pura (N:M), si el "padre" (la oficina) desaparece,
lo lógico es que la relación desaparezca con él (CASCADE) 
o que el sistema te impida borrar la oficina mientras tenga empleados (RESTRICT).'
-- 🔴 Nivel 4: Casos Prácticos de Diseño
-- Escenarios de integridad en Nexus

-- 8. Reestructuración de Productos: Queremos eliminar un producto del catálogo sin perder su histórico en pedidos antiguos. Propón una estrategia: ¿usarías RESTRICT, SET NULL o borrado lógico (activo = 0)? Aplica la solución técnica elegida.
'No borras el registro, 
solo le cambias el estado para que deje de aparecer en las ventas nuevas, 
protegiendo así toda la información del pasado.'
-- 9. Diagnóstico de Restricciones: Identifica en el script de creación de Nexus todas las relaciones que no tienen definida una acción específica. Recuerda que, por defecto, MySQL aplica RESTRICT. Cámbialas a la opción que consideres más segura para un entorno de facturación real.

