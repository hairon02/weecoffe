Feature: Registro de ventas en el punto de venta

Background

Dado que el operador ha iniciado sesión en el sistema
Y se encuentra en la pantalla de ventas

Scenario: Registrar venta con productos de café y pan

Cuando el operador agrega un producto de café y un producto de pan al pedido
Entonces el sistema permite completar la venta en una sola transacción
Y se genera un único ticket para el cliente
Y cada producto queda registrado con su categoría correspondiente

Feature: Clasificación automática de productos vendidos

Background

Dado que existen productos registrados con categoría Panadería o Café

Scenario: Etiquetar automáticamente el origen de un producto vendido

Cuando el operador registra la venta de un producto
Entonces el sistema etiqueta la venta con la categoría correspondiente
Y la venta queda registrada para los reportes financieros de esa categoría

Feature: Venta de combos

Background

Dado que existen combos configurados en el sistema
Y el operador está en la pantalla de ventas

Scenario: Registrar la venta de un combo de café y pan

Cuando el operador selecciona un combo para agregar al pedido
Entonces el sistema agrega los productos incluidos en el combo al pedido
Y aplica el precio definido para el combo
Y registra cada producto con su categoría correspondiente

Feature: Generación de ticket de venta

Background

Dado que el operador está registrando un pedido en el sistema

Scenario: Generar ticket al finalizar una venta

Cuando el operador confirma el cobro del pedido
Entonces el sistema registra la venta
Y genera un ticket único con los productos vendidos y el total pagado

Feature: Corte de caja por turno

Background

Dado que el operador tiene un turno activo en el sistema

Scenario: Realizar corte de caja al finalizar el turno

Cuando el operador solicita realizar el corte de caja
Entonces el sistema calcula el total vendido durante el turno
Y registra el resultado del corte de caja
Y no permite registrar nuevas ventas en ese turno

Feature: Inicio de turno de ventas

Background

Dado que el sistema permite gestionar turnos de operadores

Scenario: Iniciar un nuevo turno de ventas

Cuando un operador inicia sesión para comenzar su turno
Entonces el sistema crea un nuevo turno activo
Y las ventas registradas quedan asociadas a ese operador

Feature: Reporte financiero diario

Background

Dado que existen ventas registradas durante el día

Scenario: Generar reporte diario de ventas

Cuando el administrador solicita el reporte del día
Entonces el sistema muestra el total de ventas del día
Y muestra el total correspondiente a Panadería
Y muestra el total correspondiente a Café

Feature: Actualización de inventario al vender

Background

Dado que existen productos con inventario registrado en el sistema

Scenario: Descontar inventario al registrar una venta

Cuando el operador registra la venta de un producto
Entonces el sistema descuenta la cantidad vendida del inventario
Y actualiza el stock disponible del producto

Feature: Registro posterior de ventas manuales

Background

Dado que ocurrió una falla del sistema durante el día

Scenario: Registrar ventas realizadas manualmente

Cuando el administrador registra una venta realizada fuera del sistema
Entonces el sistema guarda la venta en el historial del día
Y la incluye en los reportes de ventas correspondientes
