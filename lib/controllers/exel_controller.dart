import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class ExcelService {
  static Future<bool> exportarReporteCisterna({
    required String conductor,
    required String licencia,
    required String capacidad,
    required String placaTractor,
    required String placaCisterna,
    required List<String> observaciones,
  }) async {
    try {
      // Instancia de Excel vacía
      var excel = Excel.createExcel();
      String sheetName = "Reporte Cisterna";
      excel.rename('Sheet1', sheetName);
      Sheet sheetObject = excel[sheetName];

      // Estilos corregidos para las versiones más recientes de la librería Excel
      CellStyle headerStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#1565C0'), // Azul oscuro industrial directamente como constructor
        fontColorHex: ExcelColor.fromHexString('#FFFFFF'),       // Blanco
        fontFamily: getFontFamily(FontFamily.Calibri),
        bold: true,
      );

      CellStyle subHeaderStyle = CellStyle(
        backgroundColorHex: ExcelColor.fromHexString('#E0E0E0'), // Gris claro
        fontFamily: getFontFamily(FontFamily.Calibri),
        bold: true,
      );
      // Encabezados y Datos Generales
      sheetObject.appendRow([TextCellValue('DATOS GENERALES DEL REGISTRO')]);
      sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).cellStyle = subHeaderStyle;

      sheetObject.appendRow([TextCellValue('Campo'), TextCellValue('Valor')]);
      sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1)).cellStyle = headerStyle;
      sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: 1)).cellStyle = headerStyle;

      // Inyección de valores recibidos por parámetros
      sheetObject.appendRow([TextCellValue('Fecha de Registro'), TextCellValue(DateTime.now().toString().substring(0, 19))]);
      sheetObject.appendRow([TextCellValue('Nombre del Conductor'), TextCellValue(conductor)]);
      sheetObject.appendRow([TextCellValue('Número de Licencia'), TextCellValue(licencia)]);
      sheetObject.appendRow([TextCellValue('Capacidad de Cisterna'), TextCellValue(capacidad)]);
      sheetObject.appendRow([TextCellValue('N° Placa de Tractor'), TextCellValue(placaTractor)]);
      sheetObject.appendRow([TextCellValue('Placa de la Cisterna'), TextCellValue(placaCisterna)]);

      sheetObject.appendRow([]); // Espacio

      // Sección de Observaciones
      sheetObject.appendRow([TextCellValue('OBSERVACIONES REGISTRADAS')]);
      sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 8)).cellStyle = subHeaderStyle;

      if (observaciones.isEmpty) {
        sheetObject.appendRow([TextCellValue('Sin observaciones pendientes en este vehículo.')]);
      } else {
        for (int i = 0; i < observaciones.length; i++) {
          sheetObject.appendRow([TextCellValue('Obs ${i + 1}'), TextCellValue(observaciones[i])]);
        }
      }

      // Auto-ajustar ancho de columnas
      for (var col = 0; col < 2; col++) {
        sheetObject.setColumnWidth(col, 30.0);
      }

      // Guardado físico del archivo
      List<int>? fileBytes = excel.save();
      if (fileBytes != null) {
        Directory directory = await getApplicationDocumentsDirectory();
        String conductorSanitizado = conductor.isEmpty ? 'Reporte' : conductor.replaceAll(' ', '_');
        String filePath = "${directory.path}/Checklist_$conductorSanitizado.xlsx";

        File(filePath)
          ..createSync(recursive: true)
          ..writeAsBytesSync(fileBytes);

        // Menú nativo para compartir por WhatsApp / Correo
        await Share.shareXFiles([XFile(filePath)], text: 'Reporte Excel generado del Camión Cisterna.');
        return true; // Retorna éxito
      }
      return false;
    } catch (e) {
      print("Error en ExcelService: $e");
      return false;
    }
  }
}