import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../database/database_helper.dart';
import '../../models/venta.dart';
import '../../models/producto.dart';
import '../../utils/constants.dart';
import '../../utils/pdf_generator.dart';
import '../../utils/excel_generator.dart';

class ReportesScreen extends StatefulWidget {
  const ReportesScreen({super.key});

  @override
  State<ReportesScreen> createState() => _ReportesScreenState();
}

class _ReportesScreenState extends State<ReportesScreen> {
  DateTime _fechaInicio = DateTime.now().subtract(const Duration(days: 30));
  DateTime _fechaFin = DateTime.now();
  bool _isLoading = false;

  List<Venta> _ventas = [];
  List<Producto> _productos = [];
  double _totalVentas = 0;
  double _gananciaTotal = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _isLoading = true);

    try {
      final ventas = await DatabaseHelper.instance.getVentasPorFecha(
        _fechaInicio,
        _fechaFin.add(const Duration(days: 1)),
      );

      final productos = await DatabaseHelper.instance.getProductos();

      double total = 0;
      double ganancia = 0;

      for (var venta in ventas) {
        total += venta.total;
        final detalles =
            await DatabaseHelper.instance.getDetallesVenta(venta.id!);
        for (var detalle in detalles) {
          final producto = productos.firstWhere(
            (p) => p.id == detalle.productoId,
            orElse: () => Producto(
              nombre: '',
              costoCompra: 0,
              precioVenta: 0,
              stock: 0,
            ),
          );
          ganancia += (detalle.precioUnitario - producto.costoCompra) *
              detalle.cantidad;
        }
      }

      setState(() {
        _ventas = ventas;
        _productos = productos;
        _totalVentas = total;
        _gananciaTotal = ganancia;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar datos: $e')),
        );
      }
    }
  }

  Future<void> _seleccionarRangoFechas() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(start: _fechaInicio, end: _fechaFin),
    );

    if (picked != null) {
      setState(() {
        _fechaInicio = picked.start;
        _fechaFin = picked.end;
      });
      _cargarDatos();
    }
  }

  Future<void> _generarPDF() async {
    setState(() => _isLoading = true);

    try {
      await PDFGenerator.generarReporteVentas(
        ventas: _ventas,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
        totalVentas: _totalVentas,
        gananciaTotal: _gananciaTotal,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte PDF generado'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al generar PDF: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _generarExcel() async {
    setState(() => _isLoading = true);

    try {
      final filePath = await ExcelGenerator.generarReporteVentas(
        ventas: _ventas,
        productos: _productos,
        fechaInicio: _fechaInicio,
        fechaFin: _fechaFin,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Archivo guardado en:\n$filePath'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {},
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al generar Excel: $e')),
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
    final formatDate = DateFormat('dd/MM/yyyy');
    final productosBajoStock =
        _productos.where((p) => p.stock <= p.stockMinimo).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _seleccionarRangoFechas,
            tooltip: 'Seleccionar rango',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Rango de fechas
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Período del reporte',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${formatDate.format(_fechaInicio)} - ${formatDate.format(_fechaFin)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Resumen de ventas
                  const Text(
                    'Resumen de Ventas',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Total de Ventas',
                    value: formatCurrency.format(_totalVentas),
                    icon: Icons.attach_money,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Ganancia Estimada',
                    value: formatCurrency.format(_gananciaTotal),
                    icon: Icons.trending_up,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Número de Ventas',
                    value: '${_ventas.length}',
                    icon: Icons.receipt_long,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Ticket Promedio',
                    value: _ventas.isEmpty
                        ? formatCurrency.format(0)
                        : formatCurrency.format(_totalVentas / _ventas.length),
                    icon: Icons.calculate,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 24),

                  // Resumen de inventario
                  const Text(
                    'Resumen de Inventario',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Total de Productos',
                    value: '${_productos.length}',
                    icon: Icons.inventory_2,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Productos Bajo Stock',
                    value: '$productosBajoStock',
                    icon: Icons.warning,
                    color: productosBajoStock > 0
                        ? AppColors.error
                        : AppColors.success,
                  ),
                  const SizedBox(height: 12),

                  _StatCard(
                    title: 'Valor del Inventario',
                    value: formatCurrency.format(
                      _productos.fold<double>(
                        0,
                        (sum, p) => sum + (p.precioVenta * p.stock),
                      ),
                    ),
                    icon: Icons.account_balance_wallet,
                    color: Colors.teal,
                  ),
                  const SizedBox(height: 24),

                  // Productos más vendidos
                  if (_ventas.isNotEmpty) ...[
                    const Text(
                      'Productos Más Vendidos',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _obtenerProductosMasVendidos(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }

                        final productos = snapshot.data!;
                        return Card(
                          child: ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: productos.take(5).length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final item = productos[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                title: Text(item['nombre']),
                                subtitle: Text(
                                    '${item['cantidad']} unidades vendidas'),
                                trailing: Text(
                                  formatCurrency.format(item['total']),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.success,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Botones de exportación
                  const Text(
                    'Exportar Reportes',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: _generarPDF,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exportar a PDF'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 12),

                  ElevatedButton.icon(
                    onPressed: _generarExcel,
                    icon: const Icon(Icons.table_chart),
                    label: const Text('Exportar a Excel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
    );
  }

  Future<List<Map<String, dynamic>>> _obtenerProductosMasVendidos() async {
    Map<int, Map<String, dynamic>> productoVentas = {};

    for (var venta in _ventas) {
      final detalles =
          await DatabaseHelper.instance.getDetallesVenta(venta.id!);
      for (var detalle in detalles) {
        if (productoVentas.containsKey(detalle.productoId)) {
          productoVentas[detalle.productoId]!['cantidad'] += detalle.cantidad;
          productoVentas[detalle.productoId]!['total'] += detalle.subtotal;
        } else {
          productoVentas[detalle.productoId] = {
            'nombre': detalle.nombreProducto,
            'cantidad': detalle.cantidad,
            'total': detalle.subtotal,
          };
        }
      }
    }

    final lista = productoVentas.values.toList();
    lista
        .sort((a, b) => (b['cantidad'] as int).compareTo(a['cantidad'] as int));
    return lista;
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
