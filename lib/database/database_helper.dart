import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/producto.dart';
import '../models/cliente.dart';
import '../models/proveedor.dart';
import '../models/venta.dart';
import '../models/detalle_venta.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tiendita.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabla de productos
    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        codigoBarras TEXT,
        costoCompra REAL NOT NULL,
        precioVenta REAL NOT NULL,
        stock INTEGER NOT NULL,
        stockMinimo INTEGER NOT NULL,
        imagenPath TEXT,
        fechaRegistro TEXT NOT NULL
      )
    ''');

    // Tabla de clientes
    await db.execute('''
      CREATE TABLE clientes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        telefono TEXT,
        email TEXT,
        direccion TEXT,
        puntosLealtad INTEGER DEFAULT 0,
        fechaRegistro TEXT NOT NULL
      )
    ''');

    // Tabla de proveedores
    await db.execute('''
      CREATE TABLE proveedores (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        contacto TEXT,
        telefono TEXT,
        email TEXT,
        direccion TEXT,
        productosQueSuministra TEXT,
        fechaRegistro TEXT NOT NULL
      )
    ''');

    // Tabla de ventas
    await db.execute('''
      CREATE TABLE ventas (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fecha TEXT NOT NULL,
        subtotal REAL NOT NULL,
        descuento REAL DEFAULT 0,
        impuesto REAL DEFAULT 0,
        total REAL NOT NULL,
        metodoPago TEXT NOT NULL,
        clienteId INTEGER,
        nombreCliente TEXT,
        FOREIGN KEY (clienteId) REFERENCES clientes (id)
      )
    ''');

    // Tabla de detalles de venta
    await db.execute('''
      CREATE TABLE detalles_venta (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        ventaId INTEGER NOT NULL,
        productoId INTEGER NOT NULL,
        nombreProducto TEXT NOT NULL,
        cantidad INTEGER NOT NULL,
        precioUnitario REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (ventaId) REFERENCES ventas (id),
        FOREIGN KEY (productoId) REFERENCES productos (id)
      )
    ''');

    // Tabla de configuración
    await db.execute('''
      CREATE TABLE configuracion (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombreTienda TEXT,
        direccion TEXT,
        telefono TEXT,
        email TEXT,
        impuesto REAL DEFAULT 0,
        descuentoMaximo REAL DEFAULT 0
      )
    ''');

    // Insertar configuración por defecto
    await db.insert('configuracion', {
      'nombreTienda': 'Mi Tiendita',
      'direccion': '',
      'telefono': '',
      'email': '',
      'impuesto': 16.0,
      'descuentoMaximo': 20.0,
    });

    // Tabla de usuarios (para login)
    await db.execute('''
      CREATE TABLE usuarios (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        nombre TEXT NOT NULL
      )
    ''');

    // Insertar usuario por defecto
    await db.insert('usuarios', {
      'email': 'admin@tiendita.com',
      'password': 'admin123',
      'nombre': 'Administrador',
    });
  }

  // CRUD Productos
  Future<int> insertProducto(Producto producto) async {
    final db = await database;
    return await db.insert('productos', producto.toMap());
  }

  Future<List<Producto>> getProductos() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('productos');
    return List.generate(maps.length, (i) => Producto.fromMap(maps[i]));
  }

  Future<Producto?> getProductoById(int id) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Producto.fromMap(maps.first);
    }
    return null;
  }

  Future<Producto?> getProductoByCodigoBarras(String codigo) async {
    final db = await database;
    final maps = await db.query(
      'productos',
      where: 'codigoBarras = ?',
      whereArgs: [codigo],
    );
    if (maps.isNotEmpty) {
      return Producto.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProducto(Producto producto) async {
    final db = await database;
    return await db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> deleteProducto(int id) async {
    final db = await database;
    return await db.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Producto>> getProductosBajoStock() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery(
      'SELECT * FROM productos WHERE stock <= stockMinimo',
    );
    return List.generate(maps.length, (i) => Producto.fromMap(maps[i]));
  }

  // CRUD Clientes
  Future<int> insertCliente(Cliente cliente) async {
    final db = await database;
    return await db.insert('clientes', cliente.toMap());
  }

  Future<List<Cliente>> getClientes() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('clientes');
    return List.generate(maps.length, (i) => Cliente.fromMap(maps[i]));
  }

  Future<Cliente?> getClienteById(int id) async {
    final db = await database;
    final maps = await db.query(
      'clientes',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Cliente.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateCliente(Cliente cliente) async {
    final db = await database;
    return await db.update(
      'clientes',
      cliente.toMap(),
      where: 'id = ?',
      whereArgs: [cliente.id],
    );
  }

  Future<int> deleteCliente(int id) async {
    final db = await database;
    return await db.delete(
      'clientes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Proveedores
  Future<int> insertProveedor(Proveedor proveedor) async {
    final db = await database;
    return await db.insert('proveedores', proveedor.toMap());
  }

  Future<List<Proveedor>> getProveedores() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('proveedores');
    return List.generate(maps.length, (i) => Proveedor.fromMap(maps[i]));
  }

  Future<Proveedor?> getProveedorById(int id) async {
    final db = await database;
    final maps = await db.query(
      'proveedores',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Proveedor.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateProveedor(Proveedor proveedor) async {
    final db = await database;
    return await db.update(
      'proveedores',
      proveedor.toMap(),
      where: 'id = ?',
      whereArgs: [proveedor.id],
    );
  }

  Future<int> deleteProveedor(int id) async {
    final db = await database;
    return await db.delete(
      'proveedores',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD Ventas
  Future<int> insertVenta(Venta venta) async {
    final db = await database;
    return await db.insert('ventas', venta.toMap());
  }

  Future<List<Venta>> getVentas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ventas',
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Venta.fromMap(maps[i]));
  }

  Future<List<Venta>> getVentasPorFecha(DateTime inicio, DateTime fin) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ventas',
      where: 'fecha BETWEEN ? AND ?',
      whereArgs: [inicio.toIso8601String(), fin.toIso8601String()],
      orderBy: 'fecha DESC',
    );
    return List.generate(maps.length, (i) => Venta.fromMap(maps[i]));
  }

  // CRUD Detalles de Venta
  Future<int> insertDetalleVenta(DetalleVenta detalle) async {
    final db = await database;
    return await db.insert('detalles_venta', detalle.toMap());
  }

  Future<List<DetalleVenta>> getDetallesVenta(int ventaId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'detalles_venta',
      where: 'ventaId = ?',
      whereArgs: [ventaId],
    );
    return List.generate(maps.length, (i) => DetalleVenta.fromMap(maps[i]));
  }

  // Autenticación
  Future<Map<String, dynamic>?> login(String email, String password) async {
    final db = await database;
    final maps = await db.query(
      'usuarios',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  // Configuración
  Future<Map<String, dynamic>?> getConfiguracion() async {
    final db = await database;
    final maps = await db.query('configuracion', limit: 1);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return null;
  }

  Future<int> updateConfiguracion(Map<String, dynamic> config) async {
    final db = await database;
    return await db.update(
      'configuracion',
      config,
      where: 'id = ?',
      whereArgs: [config['id']],
    );
  }

  Future<void> close() async {
    final db = await database;
    db.close();
  }
}