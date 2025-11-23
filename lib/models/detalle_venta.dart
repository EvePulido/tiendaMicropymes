class DetalleVenta {
  int? id;
  int ventaId;
  int productoId;
  String nombreProducto;
  int cantidad;
  double precioUnitario;
  double subtotal;

  DetalleVenta({
    this.id,
    required this.ventaId,
    required this.productoId,
    required this.nombreProducto,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ventaId': ventaId,
      'productoId': productoId,
      'nombreProducto': nombreProducto,
      'cantidad': cantidad,
      'precioUnitario': precioUnitario,
      'subtotal': subtotal,
    };
  }

  factory DetalleVenta.fromMap(Map<String, dynamic> map) {
    return DetalleVenta(
      id: map['id'],
      ventaId: map['ventaId'],
      productoId: map['productoId'],
      nombreProducto: map['nombreProducto'],
      cantidad: map['cantidad'],
      precioUnitario: map['precioUnitario'],
      subtotal: map['subtotal'],
    );
  }
}