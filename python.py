import unittest

# ==============================================================================
# 1. MODELO DE CLASES (Diseño Orientado a Objetos)
# ==============================================================================

class Producto:
    """
    Representa un producto inmutable con su precio base y descuento aplicable.
    Eje Descriptivo: Nombres claros (precio, descuento_pct).
    Principio: Objeto Inmutable (no setters).
    """
    def __init__(self, codigo: str, nombre: str, precio: float, descuento: float = 0.0):
        # Principio: Objeto válido y completo desde su creación
        if precio <= 0 or not (0.0 <= descuento < 1.0):
            raise ValueError("El precio debe ser positivo y el descuento debe estar entre 0 y 1 (excluyendo 1).")
        
        self.codigo = codigo
        self.nombre = nombre
        self.precio = precio
        self.descuento_pct = descuento # Descuento como porcentaje (ej. 0.10 para 10%)
        
    def obtener_precio_final(self) -> float:
        """Calcula el precio del producto aplicando su descuento unitario."""
        return self.precio * (1 - self.descuento_pct)

    def __eq__(self, other):
        """Define igualdad basada en el código (Mínimo Acoplamiento)."""
        if not isinstance(other, Producto):
            return NotImplemented
        return self.codigo == other.codigo

    def __hash__(self):
        """Permite la identificación única del objeto."""
        return hash(self.codigo)

class LineaVenta:
    """
    Representa una línea en la factura de venta (un artículo escaneado).
    Principio: Alta Cohesión (su única responsabilidad es enlazar el producto con la venta).
    """
    def __init__(self, producto: Producto):
        self.producto = producto
        
    def obtener_subtotal(self) -> float:
        """Devuelve el precio final del producto."""
        return self.producto.obtener_precio_final()

class CajaRegistradora:
    """
    Gestiona el ciclo de vida de una venta (escaneo, cálculo, finalización, pago).
    Principio: Principio de Responsabilidad Única (se centra solo en la gestión de la venta).
    """
    def __init__(self):
        self.productos_escaneados = [] # Lista de objetos LineaVenta
        self.venta_finalizada = False
        self.total = 0.0
        self.pago_cliente = 0.0

    # ------------------
    # Eje Funcional: Escanear (Agregar)
    # ------------------
    def escanear_producto(self, producto: Producto):
        """Agrega un producto a la lista de compra."""
        if self.venta_finalizada:
            # Principio: Control (previene el efecto dominó de modificar una venta cerrada)
            raise Exception("No se puede escanear un producto después de finalizar la venta.")
            
        linea_venta = LineaVenta(producto)
        self.productos_escaneados.append(linea_venta)
        
    # ------------------
    # Eje Funcional: Mostrar Subtotal
    # ------------------
    def obtener_subtotal(self) -> float:
        """Calcula el subtotal acumulado de todos los productos escaneados (incluye desc. unitarios)."""
        subtotal = sum(linea.obtener_subtotal() for linea in self.productos_escaneados)
        return round(subtotal, 2)

    # ------------------
    # Eje Funcional: Finalizar Compra y Aplicar Descuentos
    # ------------------
    def finalizar_compra(self, descuento_adicional_pct: float = 0.0):
        """Calcula el total final y marca la venta como finalizada."""
        if self.venta_finalizada:
            raise Exception("La venta ya ha sido finalizada.")
            
        subtotal = self.obtener_subtotal()
        self.total = subtotal * (1 - descuento_adicional_pct)
        self.venta_finalizada = True
        return round(self.total, 2)

    # ------------------
    # Eje Funcional: Manejar Pago y Cambio
    # ------------------
    def manejar_pago(self, monto_pago: float) -> float:
        """Registra el pago del cliente y calcula el cambio a devolver."""
        if not self.venta_finalizada:
            # Principio: Objeto Válido (la venta debe estar cerrada para ser pagada)
            raise Exception("Debe finalizar la compra antes de procesar el pago.")
        if monto_pago < self.total:
            raise ValueError("El monto de pago es insuficiente.")

        self.pago_cliente = monto_pago
        cambio = self.pago_cliente - self.total
        return round(cambio, 2)

# ==============================================================================
# 2. PRUEBAS UNITARIAS (Validación de Funcionalidades)
# ==============================================================================

class TestCajaRegistradora(unittest.TestCase):
    
    def setUp(self):
        # Test Fixture: Preparación de objetos para cada prueba
        self.caja = CajaRegistradora()
        self.prod_leche = Producto("L10", "Leche", 2.50) 
        self.prod_pan = Producto("P20", "Pan", 3.00, descuento=0.10) # 10% de desc.
        self.prod_queso = Producto("Q30", "Queso", 10.00)
        
    # ------------------
    # Pruebas de Producto y Subtotal
    # ------------------

    def test_descuento_unitario_se_aplica_correctamente(self):
        """Verifica que el producto aplique su descuento (10% en $3.00 -> $2.70)."""
        precio_esperado = 2.70 
        self.assertAlmostEqual(self.prod_pan.obtener_precio_final(), precio_esperado, 2)
        
    def test_escanear_multiples_productos_actualiza_subtotal(self):
        """Verifica el subtotal acumulado con y sin descuento unitario."""
        # Leche ($2.50) + Pan ($2.70) = $5.20
        self.caja.escanear_producto(self.prod_leche)
        self.caja.escanear_producto(self.prod_pan)
        
        subtotal_esperado = 5.20
        self.assertAlmostEqual(self.caja.obtener_subtotal(), subtotal_esperado, 2)
        self.assertFalse(self.caja.venta_finalizada)
        
    # ------------------
    # Pruebas de Finalización de Compra (Aplicar Descuentos)
    # ------------------
    
    def test_finalizar_compra_sin_descuento_adicional(self):
        """Verifica que el total sea igual al subtotal cuando no hay desc. de venta."""
        self.caja.escanear_producto(self.prod_leche) # $2.50
        self.caja.escanear_producto(self.prod_queso) # $10.00
        
        total_esperado = 12.50
        total_calculado = self.caja.finalizar_compra()
        
        self.assertAlmostEqual(total_calculado, total_esperado, 2)
        self.assertTrue(self.caja.venta_finalizada)
        
    def test_finalizar_compra_aplica_descuento_adicional(self):
        """Verifica que se aplique un descuento global a la venta (20% en $10.00 -> $8.00)."""
        self.caja.escanear_producto(self.prod_queso) # $10.00
        
        total_esperado = 8.00
        total_calculado = self.caja.finalizar_compra(descuento_adicional_pct=0.20)
        
        self.assertAlmostEqual(total_calculado, total_esperado, 2)
        
    # ------------------
    # Pruebas de Pago y Cambio
    # ------------------
    
    def test_manejar_pago_calcula_cambio_correcto(self):
        """Verifica el cálculo de cambio ($5.00 - $2.50 = $2.50)."""
        self.caja.escanear_producto(self.prod_leche) # $2.50
        self.caja.finalizar_compra() # Total: $2.50
        
        pago = 5.00
        cambio_esperado = 2.50
        cambio_calculado = self.caja.manejar_pago(pago)
        
        self.assertAlmostEqual(cambio_calculado, cambio_esperado, 2)
        
    def test_pago_insuficiente_lanza_excepcion(self):
        """Verifica que un pago menor al total arroje un error (Principio: Objeto Válido)."""
        self.caja.escanear_producto(self.prod_queso) # $10.00
        self.caja.finalizar_compra()
        
        with self.assertRaises(ValueError):
            self.caja.manejar_pago(9.99)

    # ------------------
    # Pruebas de Flujo (Integración / Control)
    # ------------------
    
    def test_no_se_puede_pagar_sin_finalizar_compra(self):
        """Asegura que se cumpla el orden de las operaciones."""
        self.caja.escanear_producto(self.prod_leche)
        
        with self.assertRaises(Exception):
            self.caja.manejar_pago(5.00) # Intenta pagar antes de finalizar

    def test_flujo_completo_con_doble_descuento(self):
        """Verifica el proceso completo: Desc. unitario + Desc. de venta + Pago y Cambio."""
        
        # 1. Escaneo: Pan ($3.00 con 10% desc. -> $2.70)
        self.caja.escanear_producto(self.prod_pan) 
        
        # 2. Finalizar: Aplicar 10% adicional a la venta
        # $2.70 * 0.90 = $2.43 (Total)
        total_final = self.caja.finalizar_compra(descuento_adicional_pct=0.10) 
        self.assertAlmostEqual(total_final, 2.43, 2)
        
        # 3. Pago: Paga con $5.00
        cambio = self.caja.manejar_pago(5.00)
        self.assertAlmostEqual(cambio, 2.57, 2) # $5.00 - $2.43 = $2.57

# ==============================================================================
# 3. EJECUCIÓN DEL SCRIPT
# ==============================================================================

if __name__ == '__main__':
    # Ejecuta todas las pruebas unitarias definidas en TestCajaRegistradora
    print("Iniciando pruebas unitarias para la Caja Registradora...")
    unittest.main(argv=['first-arg-is-ignored'], exit=False)
    print("Pruebas completadas.")