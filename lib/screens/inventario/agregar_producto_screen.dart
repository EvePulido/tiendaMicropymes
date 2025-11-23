import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:io';
import '../../database/database_helper.dart';
import '../../models/producto.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AgregarProductoScreen extends StatefulWidget {
  final Producto? producto;

  const AgregarProductoScreen({super.key, this.producto});

  @override
  State<AgregarProductoScreen> createState() => _AgregarProductoScreenState();
}

class _AgregarProductoScreenState extends State<AgregarProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _descripcionController = TextEditingController();
  final _codigoBarrasController = TextEditingController();
  final _costoCompraController = TextEditingController();
  final _precioVentaController = TextEditingController();
  final _stockController = TextEditingController();
  final _stockMinimoController = TextEditingController();

  String? _imagenPath;
  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.producto != null) {
      _isEditMode = true;
      _cargarDatosProducto();
    }
  }

  void _cargarDatosProducto() {
    final p = widget.producto!;
    _nombreController.text = p.nombre;
    _descripcionController.text = p.descripcion ?? '';
    _codigoBarrasController.text = p.codigoBarras ?? '';
    _costoCompraController.text = p.costoCompra.toString();
    _precioVentaController.text = p.precioVenta.toString();
    _stockController.text = p.stock.toString();
    _stockMinimoController.text = p.stockMinimo.toString();
    _imagenPath = p.imagenPath;
  }

  Future<void> _escanearCodigoBarras() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _ScannerScreen(
          onDetect: (codigo) {
            setState(() => _codigoBarrasController.text = codigo);
          },
        ),
      ),
    );
  }

  Future<void> _seleccionarImagen() async {
    final ImagePicker picker = ImagePicker();
    
    final opcion = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Seleccionar imagen'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto'),
              onTap: () => Navigator.pop(context, 1),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Seleccionar de galería'),
              onTap: () => Navigator.pop(context, 2),
            ),
            if (_imagenPath != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Eliminar imagen'),
                onTap: () => Navigator.pop(context, 3),
              ),
          ],
        ),
      ),
    );

    if (opcion == null) return;

    if (opcion == 3) {
      setState(() => _imagenPath = null);
      return;
    }

    final XFile? image = await picker.pickImage(
      source: opcion == 1 ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() => _imagenPath = image.path);
    }
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final producto = Producto(
        id: widget.producto?.id,
        nombre: _nombreController.text.trim(),
        descripcion: _descripcionController.text.trim().isEmpty
            ? null
            : _descripcionController.text.trim(),
        codigoBarras: _codigoBarrasController.text.trim().isEmpty
            ? null
            : _codigoBarrasController.text.trim(),
        costoCompra: double.parse(_costoCompraController.text),
        precioVenta: double.parse(_precioVentaController.text),
        stock: int.parse(_stockController.text),
        stockMinimo: int.parse(_stockMinimoController.text),
        imagenPath: _imagenPath,
        fechaRegistro: widget.producto?.fechaRegistro,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProducto(producto);
      } else {
        await DatabaseHelper.instance.insertProducto(producto);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditMode
                ? 'Producto actualizado'
                : 'Producto agregado'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Editar Producto' : 'Nuevo Producto'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Imagen del producto
            Center(
              child: GestureDetector(
                onTap: _seleccionarImagen,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey[400]!),
                  ),
                  child: _imagenPath != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_imagenPath!),
                            fit: BoxFit.cover,
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo,
                                size: 40, color: Colors.grey[600]),
                            const SizedBox(height: 8),
                            Text(
                              'Agregar imagen',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nombre
            CustomTextField(
              label: 'Nombre del producto *',
              controller: _nombreController,
              prefixIcon: const Icon(Icons.inventory_2),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Descripción
            CustomTextField(
              label: 'Descripción',
              controller: _descripcionController,
              maxLines: 3,
              prefixIcon: const Icon(Icons.description),
            ),
            const SizedBox(height: 16),

            // Código de barras
            CustomTextField(
              label: 'Código de barras',
              controller: _codigoBarrasController,
              prefixIcon: const Icon(Icons.qr_code),
              suffixIcon: IconButton(
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: _escanearCodigoBarras,
                tooltip: 'Escanear código',
              ),
            ),
            const SizedBox(height: 16),

            // Costo y Precio
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Costo de compra *',
                    controller: _costoCompraController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.attach_money),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Precio de venta *',
                    controller: _precioVentaController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.sell),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                          RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      final precio = double.tryParse(value);
                      if (precio == null) {
                        return 'Número inválido';
                      }
                      final costo =
                          double.tryParse(_costoCompraController.text) ?? 0;
                      if (precio < costo) {
                        return 'Debe ser mayor al costo';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Stock
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    label: 'Stock actual *',
                    controller: _stockController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.inventory),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomTextField(
                    label: 'Stock mínimo *',
                    controller: _stockMinimoController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.warning),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Requerido';
                      }
                      if (int.tryParse(value) == null) {
                        return 'Número inválido';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Botón guardar
            CustomButton(
              text: _isEditMode ? 'Actualizar Producto' : 'Guardar Producto',
              onPressed: _guardarProducto,
              isLoading: _isLoading,
              icon: Icons.save,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _descripcionController.dispose();
    _codigoBarrasController.dispose();
    _costoCompraController.dispose();
    _precioVentaController.dispose();
    _stockController.dispose();
    _stockMinimoController.dispose();
    super.dispose();
  }
}

// Pantalla de escaneo
class _ScannerScreen extends StatefulWidget {
  final Function(String) onDetect;

  const _ScannerScreen({required this.onDetect});

  @override
  State<_ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<_ScannerScreen> {
  final MobileScannerController controller = MobileScannerController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Escanear código de barras'),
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
              widget.onDetect(barcode.rawValue!);
              Navigator.pop(context);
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