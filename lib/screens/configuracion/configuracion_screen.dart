import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/database_helper.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ConfiguracionScreen extends StatefulWidget {
  const ConfiguracionScreen({super.key});

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreTiendaController = TextEditingController();
  final _direccionController = TextEditingController();
  final _telefonoController = TextEditingController();
  final _emailController = TextEditingController();
  final _impuestoController = TextEditingController();
  final _descuentoMaximoController = TextEditingController();

  bool _isLoading = true;
  bool _isSaving = false;
  int? _configId;

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    setState(() => _isLoading = true);
    
    try {
      final config = await DatabaseHelper.instance.getConfiguracion();
      
      if (config != null && mounted) {
        setState(() {
          _configId = config['id'];
          _nombreTiendaController.text = config['nombreTienda'] ?? '';
          _direccionController.text = config['direccion'] ?? '';
          _telefonoController.text = config['telefono'] ?? '';
          _emailController.text = config['email'] ?? '';
          _impuestoController.text = (config['impuesto'] ?? 16.0).toString();
          _descuentoMaximoController.text = (config['descuentoMaximo'] ?? 20.0).toString();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al cargar configuración: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _guardarConfiguracion() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final config = {
        'id': _configId,
        'nombreTienda': _nombreTiendaController.text.trim(),
        'direccion': _direccionController.text.trim(),
        'telefono': _telefonoController.text.trim(),
        'email': _emailController.text.trim(),
        'impuesto': double.parse(_impuestoController.text),
        'descuentoMaximo': double.parse(_descuentoMaximoController.text),
      };

      await DatabaseHelper.instance.updateConfiguracion(config);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Configuración guardada'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Información de la Tienda',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Nombre de la tienda *',
                    controller: _nombreTiendaController,
                    prefixIcon: const Icon(Icons.store),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'El nombre es obligatorio';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Dirección',
                    controller: _direccionController,
                    prefixIcon: const Icon(Icons.location_on),
                    maxLines: 2,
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
                  const SizedBox(height: 32),

                  const Text(
                    'Configuración de Ventas',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Impuesto (%) *',
                    controller: _impuestoController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.percent),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El impuesto es obligatorio';
                      }
                      final impuesto = double.tryParse(value);
                      if (impuesto == null || impuesto < 0 || impuesto > 100) {
                        return 'Debe estar entre 0 y 100';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    label: 'Descuento máximo (%) *',
                    controller: _descuentoMaximoController,
                    keyboardType: TextInputType.number,
                    prefixIcon: const Icon(Icons.discount),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'El descuento máximo es obligatorio';
                      }
                      final descuento = double.tryParse(value);
                      if (descuento == null || descuento < 0 || descuento > 100) {
                        return 'Debe estar entre 0 y 100';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  CustomButton(
                    text: 'Guardar Configuración',
                    onPressed: _guardarConfiguracion,
                    isLoading: _isSaving,
                    icon: Icons.save,
                  ),
                  const SizedBox(height: 16),

                  // Información de la app
                  Card(
                    color: Colors.blue[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 48,
                            color: AppColors.primary,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tiendita App',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Versión 1.0.0',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Sistema de gestión para micropymes',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _nombreTiendaController.dispose();
    _direccionController.dispose();
    _telefonoController.dispose();
    _emailController.dispose();
    _impuestoController.dispose();
    _descuentoMaximoController.dispose();
    super.dispose();
  }
}