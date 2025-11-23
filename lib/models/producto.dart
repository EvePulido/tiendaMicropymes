class Producto {
  int? id;
  String nombre;
  String? descripcion;
  String? codigoBarras;
  double costoCompra;
  double precioVenta;
  int stock;
  int stockMinimo;
  String? imagenPath;
  DateTime fechaRegistro;

  Producto({
    this.id,
    required this.nombre,
    this.descripcion,
    this.codigoBarras,
    required this.costoCompra,
    required this.precioVenta,
    required this.stock,
    this.stockMinimo = 5,
    this.imagenPath,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'codigoBarras': codigoBarras,
      'costoCompra': costoCompra,
      'precioVenta': precioVenta,
      'stock': stock,
      'stockMinimo': stockMinimo,
      'imagenPath': imagenPath,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      codigoBarras: map['codigoBarras'],
      costoCompra: map['costoCompra'],
      precioVenta: map['precioVenta'],
      stock: map['stock'],
      stockMinimo: map['stockMinimo'],
      imagenPath: map['imagenPath'],
      fechaRegistro: DateTime.parse(map['fechaRegistro']),
    );
  }
}