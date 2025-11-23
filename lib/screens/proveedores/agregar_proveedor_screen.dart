import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/proveedor.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AgregarProveedorScreen extends StatefulWidget {
  final Proveedor? proveedor;

  const AgregarProveedorScreen({super.key, this.proveedor});

  @override
  State<AgregarProveedorScreen> createState() => _AgregarProveedorScreenState();
}

class _AgregarProveedorScreenState extends State<AgregarProveedorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _contactoController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  final _direccionController = TextEditingController();
  final _productosController = TextEditingController();

  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.proveedor != null) {
      _isEditMode = true;
      _cargarDatosProveedor();
    }
  }

  void _cargarDatosProveedor() {
    final p = widget.proveedor!;
    _nombreController.text = p.nombre;
    _contactoController.text = p.contacto ?? '';
    _telefonoController.text = p.telefono ?? '';
    _emailController.text = p.email ?? '';
    _direccionController.text = p.direccion ?? '';
    _productosController.text = p.productosQueSuministra ?? '';
  }

  Future<void> _guardarProveedor() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final proveedor = Proveedor(
        id: widget.proveedor?.id,
        nombre: _nombreController.text.trim(),
        contacto: _contactoController.text.trim().isEmpty
            ? null
            : _contactoController.text.trim(),
        telefono: _telefonoController.text.trim().isEmpty
            ? null
            : _telefonoController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        direccion: _direccionController.text.trim().isEmpty
            ? null
            : _direccionController.text.trim(),
        productosQueSuministra: _productosController.text.trim().isEmpty
            ? null
            : _productosController.text.trim(),
        fechaRegistro: widget.proveedor?.fechaRegistro,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateProveedor(proveedor);
      } else {
        await DatabaseHelper.instance.insertProveedor(proveedor);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                _isEditMode ? 'Proveedor actualizado' : 'Proveedor agregado'),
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
        title: Text(_isEditMode ? 'Editar Proveedor' : 'Nuevo Proveedor'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomTextField(
              label: 'Nombre de la empresa *',
              controller: _nombreController,
              prefixIcon: const Icon(Icons.business),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Persona de contacto',
              controller: _contactoController,
              prefixIcon: const Icon(Icons.person),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Teléfono',
              controller: _telefonoController,
              keyboardType: TextInputType.phone,
              prefixIcon: const Icon(Icons.phone),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Email',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: const Icon(Icons.email),
              validator: (value) {
                if (value != null && value.isNotEmpty && !value.contains('@')) {
                  return 'Email inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Dirección',
              controller: _direccionController,
              maxLines: 2,
              prefixIcon: const Icon(Icons.location_on),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Productos que suministra',
              controller: _productosController,
              maxLines: 3,
              prefixIcon: const Icon(Icons.inventory_2),
              hint: 'Ej: Bebidas, snacks, productos de limpieza',
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: _isEditMode ? 'Actualizar Proveedor' : 'Guardar Proveedor',
              onPressed: _guardarProveedor,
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
    _contactoController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    _direccionController.dispose();
    _productosController.dispose();
    super.dispose();
  }
}
