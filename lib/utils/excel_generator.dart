import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../models/venta.dart';
import '../models/producto.dart';

class ExcelGenerator {
  static Future<String> generarReporteVentas({
    required List<Venta> ventas,
    required List<Producto> productos,
    required DateTime fechaInicio,
    required DateTime fechaFin,
  }) async {
    final excel = Excel.createExcel();
    final formatDate = DateFormat('dd/MM/yyyy HH:mm');

    // Hoja de ventas
    Sheet sheetVentas = excel['Ventas'];
    
    // Encabezados
    sheetVentas.appendRow([
      TextCellValue('ID'),
      TextCellValue('Fecha'),
      TextCellValue('Cliente'),
      TextCellValue('Método de Pago'),
      TextCellValue('Subtotal'),
      TextCellValue('Descuento'),
      TextCellValue('Impuesto'),
      TextCellValue('Total'),
    ]);

    // Datos de ventas
    for (var venta in ventas) {
      sheetVentas.appendRow([
        IntCellValue(venta.id ?? 0),
        TextCellValue(formatDate.format(venta.fecha)),
        TextCellValue(venta.nombreCliente ?? 'Sin cliente'),
        TextCellValue(venta.metodoPago),
        DoubleCellValue(venta.subtotal),
        DoubleCellValue(venta.descuento),
        DoubleCellValue(venta.impuesto),
        DoubleCellValue(venta.total),
      ]);
    }

    // Hoja de inventario
    Sheet sheetInventario = excel['Inventario'];
    
    sheetInventario.appendRow([
      TextCellValue('ID'),
      TextCellValue('Nombre'),
      TextCellValue('Código de Barras'),
      TextCellValue('Costo Compra'),
      TextCellValue('Precio Venta'),
      TextCellValue('Stock'),
      TextCellValue('Stock Mínimo'),
      TextCellValue('Estado'),
    ]);

    for (var producto in productos) {
      sheetInventario.appendRow([
        IntCellValue(producto.id ?? 0),
        TextCellValue(producto.nombre),
        TextCellValue(producto.codigoBarras ?? 'N/A'),
        DoubleCellValue(producto.costoCompra),
        DoubleCellValue(producto.precioVenta),
        IntCellValue(producto.stock),
        IntCellValue(producto.stockMinimo),
        TextCellValue(producto.stock <= producto.stockMinimo ? 'Bajo Stock' : 'Normal'),
      ]);
    }

    // Hoja de resumen
    Sheet sheetResumen = excel['Resumen'];
    
    sheetResumen.appendRow([TextCellValue('REPORTE DE VENTAS')]);
    sheetResumen.appendRow([]);
    sheetResumen.appendRow([
      TextCellValue('Período:'),
      TextCellValue('${DateFormat('dd/MM/yyyy').format(fechaInicio)} - ${DateFormat('dd/MM/yyyy').format(fechaFin)}'),
    ]);
    sheetResumen.appendRow([]);
    sheetResumen.appendRow([TextCellValue('RESUMEN')]);
    sheetResumen.appendRow([
      TextCellValue('Total de ventas:'),
      IntCellValue(ventas.length),
    ]);
    sheetResumen.appendRow([
      TextCellValue('Monto total:'),
      DoubleCellValue(ventas.fold(0.0, (sum, v) => sum + v.total)),
    ]);
    sheetResumen.appendRow([
      TextCellValue('Productos registrados:'),
      IntCellValue(productos.length),
    ]);
    sheetResumen.appendRow([
      TextCellValue('Productos bajo stock:'),
      IntCellValue(productos.where((p) => p.stock <= p.stockMinimo).length),
    ]);

    // Guardar archivo en carpeta de Descargas (accesible para el usuario)
    Directory? directory;
    
    if (Platform.isAndroid) {
      // En Android, usar la carpeta de Descargas
      directory = Directory('/storage/emulated/0/Download');
      
      // Si no existe, usar documentos externos
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
    } else {
      // En otras plataformas, usar documentos de la app
      directory = await getApplicationDocumentsDirectory();
    }
    
    final fileName = 'reporte_ventas_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${directory?.path}/$fileName';
    
    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);
      
      print('✅ Archivo guardado en: $filePath');
      return filePath; // Retornar la ruta
    }
    
    throw Exception('Error al generar el archivo Excel');
  }

  static Future<String> generarReporteInventario({
    required List<Producto> productos,
  }) async {
    final excel = Excel.createExcel();
    Sheet sheet = excel['Inventario'];

    // Encabezados
    sheet.appendRow([
      TextCellValue('ID'),
      TextCellValue('Nombre'),
      TextCellValue('Descripción'),
      TextCellValue('Código de Barras'),
      TextCellValue('Costo Compra'),
      TextCellValue('Precio Venta'),
      TextCellValue('Margen %'),
      TextCellValue('Stock Actual'),
      TextCellValue('Stock Mínimo'),
      TextCellValue('Estado'),
      TextCellValue('Valor Total'),
    ]);

    // Datos
    for (var producto in productos) {
      final margen = ((producto.precioVenta - producto.costoCompra) /
              producto.costoCompra *
              100)
          .toStringAsFixed(2);
      final valorTotal = producto.precioVenta * producto.stock;

      sheet.appendRow([
        IntCellValue(producto.id ?? 0),
        TextCellValue(producto.nombre),
        TextCellValue(producto.descripcion ?? ''),
        TextCellValue(producto.codigoBarras ?? 'N/A'),
        DoubleCellValue(producto.costoCompra),
        DoubleCellValue(producto.precioVenta),
        TextCellValue(margen),
        IntCellValue(producto.stock),
        IntCellValue(producto.stockMinimo),
        TextCellValue(producto.stock <= producto.stockMinimo ? 'ALERTA' : 'OK'),
        DoubleCellValue(valorTotal),
      ]);
    }

    // Guardar en carpeta de Descargas
    Directory? directory;
    
    if (Platform.isAndroid) {
      directory = Directory('/storage/emulated/0/Download');
      if (!await directory.exists()) {
        directory = await getExternalStorageDirectory();
      }
    } else {
      directory = await getApplicationDocumentsDirectory();
    }
    
    final fileName = 'inventario_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${directory?.path}/$fileName';

    final fileBytes = excel.save();
    if (fileBytes != null) {
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);
      
      print('✅ Archivo guardado en: $filePath');
      return filePath;
    }
    
    throw Exception('Error al generar el archivo Excel');
  }
}