import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../database/database_helper.dart';
import '../../models/producto.dart';
import '../../models/cliente.dart';
import '../../models/venta.dart';
import '../../models/detalle_venta.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

class NuevaVentaScreen extends StatefulWidget {
  const NuevaVentaScreen({super.key});

  @override
  State<NuevaVentaScreen> createState() => _NuevaVentaScreenState();
}

class _NuevaVentaScreenState extends State<NuevaVentaScreen> {
  final List<_ItemVenta> _items = [];
  final _descuentoController = TextEditingController(text: '0');

  List<Producto> _productos = [];
  List<Cliente> _clientes = [];
  Cliente? _clienteSeleccionado;
  String _metodoPago = 'Efectivo';
  double _impuestoPorcentaje = 16.0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final productos = await DatabaseHelper.instance.getProductos();
    final clientes = await DatabaseHelper.instance.getClientes();
    final config = await DatabaseHelper.instance.getConfiguracion();

    setState(() {
      _productos = productos;
      _clientes = clientes;
      if (config != null) {
        _impuestoPorcentaje = config['impuesto'] ?? 16.0;
      }
    });
  }

  Future<void> _escanearProducto() async {
    final codigo = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => _ScannerScreen(),
      ),
    );

    if (codigo != null) {
      final producto =
          await DatabaseHelper.instance.getProductoByCodigoBarras(codigo);
      if (producto != null) {
        _agregarProducto(producto);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Producto no encontrado')),
          );
        }
      }
    }
  }

  void _buscarProducto() async {
    final producto = await showSearch<Producto>(
      context: context,
      delegate: _ProductoSearchDelegate(_productos),
    );

    if (producto != null) {
      _agregarProducto(producto);
    }
  }

  void _agregarProducto(Producto producto) {
    if (producto.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Producto sin stock'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      final index =
          _items.indexWhere((item) => item.producto.id == producto.id);
      if (index >= 0) {
        if (_items[index].cantidad < producto.stock) {
          _items[index].cantidad++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No hay suficiente stock')),
          );
        }
      } else {
        _items.add(_ItemVenta(producto: producto, cantidad: 1));
      }
    });
  }

  void _eliminarItem(int index) {
    setState(() => _items.removeAt(index));
  }

  double get _subtotal {
    return _items.fold(
        0, (sum, item) => sum + (item.producto.precioVenta * item.cantidad));
  }

  double get _descuento {
    return double.tryParse(_descuentoController.text) ?? 0;
  }

  double get _impuesto {
    return (_subtotal - _descuento) * (_impuestoPorcentaje / 100);
  }

  double get _total {
    return _subtotal - _descuento + _impuesto;
  }

  Future<void> _procesarVenta() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Agregue productos a la venta')),
      );
      return;
    }

    // Verificar stock
    for (var item in _items) {
      final producto =
          await DatabaseHelper.instance.getProductoById(item.producto.id!);
      if (producto == null || producto.stock < item.cantidad) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Stock insuficiente para ${item.producto.nombre}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      // Crear venta
      final venta = Venta(
        subtotal: _subtotal,
        descuento: _descuento,
        impuesto: _impuesto,
        total: _total,
        metodoPago: _metodoPago,
        clienteId: _clienteSeleccionado?.id,
        nombreCliente: _clienteSeleccionado?.nombre,
      );

      final ventaId = await DatabaseHelper.instance.insertVenta(venta);

      // Crear detalles y actualizar stock
      for (var item in _items) {
        final detalle = DetalleVenta(
          ventaId: ventaId,
          productoId: item.producto.id!,
          nombreProducto: item.producto.nombre,
          cantidad: item.cantidad,
          precioUnitario: item.producto.precioVenta,
          subtotal: item.producto.precioVenta * item.cantidad,
        );

        await DatabaseHelper.instance.insertDetalleVenta(detalle);

        // Actualizar stock
        final producto = item.producto;
        producto.stock -= item.cantidad;
        await DatabaseHelper.instance.updateProducto(producto);
      }

      // Actualizar puntos del cliente
      if (_clienteSeleccionado != null) {
        _clienteSeleccionado!.puntosLealtad += _total.toInt();
        await DatabaseHelper.instance.updateCliente(_clienteSeleccionado!);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Venta registrada exitosamente'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al procesar venta: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Venta'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Opciones de búsqueda
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _buscarProducto,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar producto'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _escanearProducto,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Escanear'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          // Lista de productos
          Expanded(
            child: _items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No hay productos en la venta',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          child: Row(
                            children: [
                              // Información del producto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.producto.nombre,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      formatCurrency
                                          .format(item.producto.precioVenta),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Controles de cantidad
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Botón disminuir
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle,
                                        size: 24),
                                    color: AppColors.error,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        if (item.cantidad > 1) {
                                          item.cantidad--;
                                        } else {
                                          _eliminarItem(index);
                                        }
                                      });
                                    },
                                  ),

                                  // Cantidad
                                  Container(
                                    constraints:
                                        const BoxConstraints(minWidth: 30),
                                    child: Text(
                                      '${item.cantidad}',
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),

                                  // Botón aumentar
                                  IconButton(
                                    icon:
                                        const Icon(Icons.add_circle, size: 24),
                                    color: AppColors.success,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    onPressed: () {
                                      if (item.cantidad < item.producto.stock) {
                                        setState(() => item.cantidad++);
                                      } else {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text('Stock insuficiente'),
                                            duration: Duration(seconds: 1),
                                          ),
                                        );
                                      }
                                    },
                                  ),

                                  // Botón eliminar
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 22),
                                    color: AppColors.error,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 32,
                                      minHeight: 32,
                                    ),
                                    onPressed: () => _eliminarItem(index),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Resumen
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              children: [
                // Cliente
                DropdownButtonFormField<Cliente>(
                  value: _clienteSeleccionado,
                  decoration: const InputDecoration(
                    labelText: 'Cliente (opcional)',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: [
                    const DropdownMenuItem<Cliente>(
                      value: null,
                      child: Text('Sin cliente'),
                    ),
                    ..._clientes.map((cliente) => DropdownMenuItem(
                          value: cliente,
                          child: Text(cliente.nombre),
                        )),
                  ],
                  onChanged: (value) {
                    setState(() => _clienteSeleccionado = value);
                  },
                ),
                const SizedBox(height: 12),

                // Método de pago
                DropdownButtonFormField<String>(
                  value: _metodoPago,
                  decoration: const InputDecoration(
                    labelText: 'Método de pago',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  items: ['Efectivo', 'Tarjeta', 'Transferencia']
                      .map((metodo) => DropdownMenuItem(
                            value: metodo,
                            child: Text(metodo),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() => _metodoPago = value!);
                  },
                ),
                const SizedBox(height: 12),

                // Descuento
                TextField(
                  controller: _descuentoController,
                  decoration: const InputDecoration(
                    labelText: 'Descuento',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}')),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // Totales
                _TotalRow('Subtotal:', _subtotal),
                if (_descuento > 0)
                  _TotalRow('Descuento:', -_descuento, color: AppColors.error),
                _TotalRow('Impuesto ($_impuestoPorcentaje%):', _impuesto),
                const Divider(thickness: 2),
                _TotalRow(
                  'Total:',
                  _total,
                  fontSize: 24,
                  isBold: true,
                  color: AppColors.success,
                ),
                const SizedBox(height: 16),

                // Botón procesar
                CustomButton(
                  text: 'Procesar Venta',
                  onPressed: _procesarVenta,
                  isLoading: _isLoading,
                  icon: Icons.check,
                  color: AppColors.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _descuentoController.dispose();
    super.dispose();
  }
}

class _ItemVenta {
  final Producto producto;
  int cantidad;

  _ItemVenta({required this.producto, required this.cantidad});
}

class _TotalRow extends StatelessWidget {
  final String label;
  final double amount;
  final double fontSize;
  final bool isBold;
  final Color? color;

  const _TotalRow(
    this.label,
    this.amount, {
    this.fontSize = 16,
    this.isBold = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            formatCurrency.format(amount),
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductoSearchDelegate extends SearchDelegate<Producto> {
  final List<Producto> productos;

  _ProductoSearchDelegate(this.productos);

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () => query = '',
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null as Producto),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final resultados = productos.where((p) {
      return p.nombre.toLowerCase().contains(query.toLowerCase()) ||
          (p.codigoBarras?.toLowerCase().contains(query.toLowerCase()) ??
              false);
    }).toList();

    return ListView.builder(
      itemCount: resultados.length,
      itemBuilder: (context, index) {
        final producto = resultados[index];
        return ListTile(
          title: Text(producto.nombre),
          subtitle: Text(
            '${formatCurrency.format(producto.precioVenta)} - Stock: ${producto.stock}',
          ),
          trailing: producto.stock > 0
              ? const Icon(Icons.add_shopping_cart, color: AppColors.primary)
              : const Icon(Icons.remove_shopping_cart, color: AppColors.error),
          enabled: producto.stock > 0,
          onTap: () => close(context, producto),
        );
      },
    );
  }
}

class _ScannerScreen extends StatefulWidget {
  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  final MobileScannerController controller = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear producto'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
      body: MobileScanner(
        controller: controller,
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            if (barcode.rawValue != null) {
              Navigator.pop(context, barcode.rawValue!);
              return;
            }
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
