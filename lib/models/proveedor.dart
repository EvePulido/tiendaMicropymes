class Proveedor {
  int? id;
  String nombre;
  String? contacto;
  String? telefono;
  String? email;
  String? direccion;
  String? productosQueSuministra;
  DateTime fechaRegistro;

  Proveedor({
    this.id,
    required this.nombre,
    this.contacto,
    this.telefono,
    this.email,
    this.direccion,
    this.productosQueSuministra,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'contacto': contacto,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
      'productosQueSuministra': productosQueSuministra,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  factory Proveedor.fromMap(Map<String, dynamic> map) {
    return Proveedor(
      id: map['id'],
      nombre: map['nombre'],
      contacto: map['contacto'],
      telefono: map['telefono'],
      email: map['email'],
      direccion: map['direccion'],
      productosQueSuministra: map['productosQueSuministra'],
      fechaRegistro: DateTime.parse(map['fechaRegistro']),
    );
  }
}