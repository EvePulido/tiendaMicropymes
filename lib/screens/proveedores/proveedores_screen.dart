import 'package:flutter/material.dart';
import '../../database/database_helper.dart';
import '../../models/proveedor.dart';
import '../../utils/constants.dart';
import 'agregar_proveedor_screen.dart';

class ProveedoresScreen extends StatefulWidget {
  const ProveedoresScreen({super.key});

  @override
  State<ProveedoresScreen> createState() => _ProveedoresScreenState();
}

class _ProveedoresScreenState extends State<ProveedoresScreen> {
  List<Proveedor> _proveedores = [];
  List<Proveedor> _proveedoresFiltrados = [];
  bool _isLoading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarProveedores();
  }

  Future<void> _cargarProveedores() async {
    setState(() => _isLoading = true);
    try {
      final proveedores = await DatabaseHelper.instance.getProveedores();
      setState(() {
        _proveedores = proveedores;
        _filtrarProveedores();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filtrarProveedores() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _proveedoresFiltrados = _proveedores.where((proveedor) {
        return proveedor.nombre.toLowerCase().contains(query) ||
            (proveedor.telefono?.toLowerCase().contains(query) ?? false) ||
            (proveedor.productosQueSuministra
                    ?.toLowerCase()
                    .contains(query) ??
                false);
      }).toList();
    });
  }

  Future<void> _eliminarProveedor(Proveedor proveedor) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Está seguro de eliminar a "${proveedor.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      try {
        await DatabaseHelper.instance.deleteProveedor(proveedor.id!);
        _cargarProveedores();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Proveedor eliminado'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al eliminar: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargarProveedores,
          ),
        ],
      ),
      body: Column(
        children: [
          // Búsqueda
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar proveedor...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filtrarProveedores();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onChanged: (_) => _filtrarProveedores(),
            ),
          ),

          const Divider(height: 1),

          // Lista de proveedores
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _proveedoresFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.local_shipping_outlined,
                              size: 80,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _proveedores.isEmpty
                                  ? 'No hay proveedores registrados'
                                  : 'No se encontraron proveedores',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _cargarProveedores,
                        child: ListView.builder(
                          itemCount: _proveedoresFiltrados.length,
                          itemBuilder: (context, index) {
                            final proveedor = _proveedoresFiltrados[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: ListTile(
                                leading: const CircleAvatar(
                                  backgroundColor: Colors.purple,
                                  child: Icon(
                                    Icons.local_shipping,
                                    color: Colors.white,
                                  ),
                                ),
                                title: Text(
                                  proveedor.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (proveedor.contacto != null)
                                      Text('👤 ${proveedor.contacto}'),
                                    if (proveedor.telefono != null)
                                      Text('📱 ${proveedor.telefono}'),
                                    if (proveedor.productosQueSuministra !=
                                        null)
                                      Text(
                                        '📦 ${proveedor.productosQueSuministra}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: AppColors.primary,
                                      ),
                                      onPressed: () async {
                                        await Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                AgregarProveedorScreen(
                                              proveedor: proveedor,
                                            ),
                                          ),
                                        );
                                        _cargarProveedores();
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: AppColors.error,
                                      ),
                                      onPressed: () =>
                                          _eliminarProveedor(proveedor),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AgregarProveedorScreen(),
            ),
          );
          _cargarProveedores();
        },
        backgroundColor: Colors.purple,
        icon: const Icon(Icons.add_business),
        label: const Text('Nuevo Proveedor'),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}