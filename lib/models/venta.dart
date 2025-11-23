class Venta {
  int? id;
  DateTime fecha;
  double subtotal;
  double descuento;
  double impuesto;
  double total;
  String metodoPago; // efectivo, tarjeta, transferencia
  int? clienteId;
  String? nombreCliente;

  Venta({
    this.id,
    DateTime? fecha,
    required this.subtotal,
    this.descuento = 0,
    this.impuesto = 0,
    required this.total,
    required this.metodoPago,
    this.clienteId,
    this.nombreCliente,
  }) : fecha = fecha ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fecha': fecha.toIso8601String(),
      'subtotal': subtotal,
      'descuento': descuento,
      'impuesto': impuesto,
      'total': total,
      'metodoPago': metodoPago,
      'clienteId': clienteId,
      'nombreCliente': nombreCliente,
    };
  }

  factory Venta.fromMap(Map<String, dynamic> map) {
    return Venta(
      id: map['id'],
      fecha: DateTime.parse(map['fecha']),
      subtotal: map['subtotal'],
      descuento: map['descuento'] ?? 0,
      impuesto: map['impuesto'] ?? 0,
      total: map['total'],
      metodoPago: map['metodoPago'],
      clienteId: map['clienteId'],
      nombreCliente: map['nombreCliente'],
    );
  }
}