import 'package:flutter/material.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import '../../models/producto.dart';
import '../../utils/constants.dart';
import 'agregar_producto_screen.dart';

class DetalleProductoScreen extends StatelessWidget {
  final Producto producto;

  const DetalleProductoScreen({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    final formatCurrency =
        NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final formatDate = DateFormat('dd/MM/yyyy');
    final stockBajo = producto.stock <= producto.stockMinimo;
    final margenGanancia = ((producto.precioVenta - producto.costoCompra) /
            producto.costoCompra *
            100)
        .toStringAsFixed(1);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Producto'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => AgregarProductoScreen(producto: producto),
                ),
              );
            },
            tooltip: 'Editar',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            if (producto.imagenPath != null)
              Container(
                width: double.infinity,
                height: 250,
                color: Colors.grey[200],
                child: Image.file(
                  File(producto.imagenPath!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(Icons.image_not_supported, size: 80),
                    );
                  },
                ),
              )
            else
              Container(
                width: double.infinity,
                height: 250,
                color: Colors.grey[200],
                child: const Icon(Icons.inventory_2, size: 80),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre
                  Text(
                    producto.nombre,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Estado del stock
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: stockBajo ? AppColors.error : AppColors.success,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          stockBajo ? Icons.warning : Icons.check_circle,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          stockBajo ? 'Stock bajo' : 'Stock normal',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Descripción
                  if (producto.descripcion != null &&
                      producto.descripcion!.isNotEmpty) ...[
                    const Text(
                      'Descripción',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      producto.descripcion!,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Información del producto
                  _InfoCard(
                    title: 'Información General',
                    children: [
                      if (producto.codigoBarras != null)
                        _InfoRow(
                          icon: Icons.qr_code,
                          label: 'Código de barras',
                          value: producto.codigoBarras!,
                        ),
                      _InfoRow(
                        icon: Icons.calendar_today,
                        label: 'Fecha de registro',
                        value: formatDate.format(producto.fechaRegistro),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Precios
                  _InfoCard(
                    title: 'Precios',
                    children: [
                      _InfoRow(
                        icon: Icons.attach_money,
                        label: 'Costo de compra',
                        value: formatCurrency.format(producto.costoCompra),
                      ),
                      _InfoRow(
                        icon: Icons.sell,
                        label: 'Precio de venta',
                        value: formatCurrency.format(producto.precioVenta),
                        valueColor: AppColors.primary,
                        valueBold: true,
                      ),
                      _InfoRow(
                        icon: Icons.trending_up,
                        label: 'Margen de ganancia',
                        value: '$margenGanancia%',
                        valueColor: AppColors.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Inventario
                  _InfoCard(
                    title: 'Inventario',
                    children: [
                      _InfoRow(
                        icon: Icons.inventory,
                        label: 'Stock actual',
                        value: '${producto.stock} unidades',
                        valueColor: stockBajo ? AppColors.error : null,
                        valueBold: true,
                      ),
                      _InfoRow(
                        icon: Icons.warning,
                        label: 'Stock mínimo',
                        value: '${producto.stockMinimo} unidades',
                      ),
                    ],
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

class _InfoCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _InfoCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: valueBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
