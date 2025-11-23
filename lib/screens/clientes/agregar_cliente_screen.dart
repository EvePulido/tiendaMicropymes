import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/cliente.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AgregarClienteScreen extends StatefulWidget {
  final Cliente? cliente;

  const AgregarClienteScreen({super.key, this.cliente});

  @override
  State<AgregarClienteScreen> createState() => _AgregarClienteScreenState();
}

class _AgregarClienteScreenState extends State<AgregarClienteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  final _direccionController = TextEditingController();

  bool _isLoading = false;
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    if (widget.cliente != null) {
      _isEditMode = true;
      _cargarDatosCliente();
    }
  }

  void _cargarDatosCliente() {
    final c = widget.cliente!;
    _nombreController.text = c.nombre;
    _telefonoController.text = c.telefono ?? '';
    _emailController.text = c.email ?? '';
    _direccionController.text = c.direccion ?? '';
  }

  Future<void> _guardarCliente() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final cliente = Cliente(
        id: widget.cliente?.id,
        nombre: _nombreController.text.trim(),
        telefono: _telefonoController.text.trim().isEmpty
            ? null
            : _telefonoController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? null
            : _emailController.text.trim(),
        direccion: _direccionController.text.trim().isEmpty
            ? null
            : _direccionController.text.trim(),
        puntosLealtad: widget.cliente?.puntosLealtad ?? 0,
        fechaRegistro: widget.cliente?.fechaRegistro,
      );

      if (_isEditMode) {
        await DatabaseHelper.instance.updateCliente(cliente);
      } else {
        await DatabaseHelper.instance.insertCliente(cliente);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(_isEditMode ? 'Cliente actualizado' : 'Cliente agregado'),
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
        title: Text(_isEditMode ? 'Editar Cliente' : 'Nuevo Cliente'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CustomTextField(
              label: 'Nombre *',
              controller: _nombreController,
              prefixIcon: const Icon(Icons.person),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El nombre es obligatorio';
                }
                return null;
              },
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
                if (value != null &&
                    value.isNotEmpty &&
                    !value.contains('@')) {
                  return 'Email inválido';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Dirección',
              controller: _direccionController,
              maxLines: 3,
              prefixIcon: const Icon(Icons.location_on),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: _isEditMode ? 'Actualizar Cliente' : 'Guardar Cliente',
              onPressed: _guardarCliente,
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
    _telefonoController.dispose();
    _emailController.dispose();
    _direccionController.dispose();
    super.dispose();
  }
}