import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/venta.dart';

class PDFGenerator {
  static Future<void> generarReporteVentas({
    required List<Venta> ventas,
    required DateTime fechaInicio,
    required DateTime fechaFin,
    required double totalVentas,
    required double gananciaTotal,
  }) async {
    final pdf = pw.Document();
    final formatCurrency = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final formatDate = DateFormat('dd/MM/yyyy');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Encabezado
              pw.Container(
                padding: const pw.EdgeInsets.all(20),
                color: PdfColors.blue,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Reporte de Ventas',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.white,
                          ),
                        ),
                        pw.SizedBox(height: 5),
                        pw.Text(
                          'Tiendita App',
                          style: const pw.TextStyle(
                            fontSize: 14,
                            color: PdfColors.white,
                          ),
                        ),
                      ],
                    ),
                    pw.Text(
                      formatDate.format(DateTime.now()),
                      style: const pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),

              // Período
              pw.Container(
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey300),
                  borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
                ),
                child: pw.Text(
                  'Período: ${formatDate.format(fechaInicio)} - ${formatDate.format(fechaFin)}',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
              pw.SizedBox(height: 20),

              // Resumen
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _buildStatBox(
                    'Total Ventas',
                    formatCurrency.format(totalVentas),
                    PdfColors.green,
                  ),
                  _buildStatBox(
                    'Ganancia',
                    formatCurrency.format(gananciaTotal),
                    PdfColors.blue,
                  ),
                  _buildStatBox(
                    'N° Ventas',
                    '${ventas.length}',
                    PdfColors.orange,
                  ),
                ],
              ),
              pw.SizedBox(height: 30),

              // Tabla de ventas
              pw.Text(
                'Detalle de Ventas',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  // Encabezado
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _buildTableCell('Fecha', isHeader: true),
                      _buildTableCell('Cliente', isHeader: true),
                      _buildTableCell('Método Pago', isHeader: true),
                      _buildTableCell('Total', isHeader: true),
                    ],
                  ),
                  // Datos
                  ...ventas.map((venta) {
                    return pw.TableRow(
                      children: [
                        _buildTableCell(formatDate.format(venta.fecha)),
                        _buildTableCell(venta.nombreCliente ?? 'N/A'),
                        _buildTableCell(venta.metodoPago),
                        _buildTableCell(formatCurrency.format(venta.total)),
                      ],
                    );
                  }),
                ],
              ),
            ],
          );
        },
      ),
    );

    // Compartir o guardar el PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildStatBox(String label, String value, PdfColor color) {
    return pw.Container(
      width: 150,
      padding: const pw.EdgeInsets.all(15),
      decoration:
      pw.BoxDecoration(
        border: pw.Border.all(color: color, width: 2),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
      ),
      child: pw.Column(
        children: [
          pw.Text(
            label,
            style: pw.TextStyle(
              fontSize: 12,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  static Future<void> generarTicketVenta({
    required int ventaId,
  }) async {
    // Implementación para generar ticket individual
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(80 * PdfPageFormat.mm, double.infinity),
        build: (pw.Context context) {
          return pw.Center(
            child: pw.Text('Ticket de venta #$ventaId'),
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}