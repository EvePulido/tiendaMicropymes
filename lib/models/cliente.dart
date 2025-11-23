class Cliente {
  int? id;
  String nombre;
  String? telefono;
  String? email;
  String? direccion;
  int puntosLealtad;
  DateTime fechaRegistro;

  Cliente({
    this.id,
    required this.nombre,
    this.telefono,
    this.email,
    this.direccion,
    this.puntosLealtad = 0,
    DateTime? fechaRegistro,
  }) : fechaRegistro = fechaRegistro ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'email': email,
      'direccion': direccion,
      'puntosLealtad': puntosLealtad,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'],
      nombre: map['nombre'],
      telefono: map['telefono'],
      email: map['email'],
      direccion: map['direccion'],
      puntosLealtad: map['puntosLealtad'] ?? 0,
      fechaRegistro: DateTime.parse(map['fechaRegistro']),
    );
  }
}