import 'package:flutter/material.dart';
import '../models/reporte_model.dart';
import '../controllers/checklist_controller.dart';

class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ChecklistController controller = ChecklistController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Historial de Registros', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
      ),
      body: FutureBuilder<List<ReporteModel>>(
        // Usamos el método que ya tienes en tu controlador para traer la data
        future: controller.obtenerReportes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay registros guardados.'));
          }

          List<ReporteModel> reportes = snapshot.data!;

          return SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(Colors.blue.shade100),
                columns: const [
                  DataColumn(label: Text('Fecha', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Conductor', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Licencia', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Placa Tracto', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Placa Cisterna', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: reportes.map((reporte) {
                  return DataRow(
                    cells: [
                      DataCell(Text(reporte.fecha.toString().substring(0, 10))),
                      DataCell(Text(reporte.conductor)),
                      DataCell(Text(reporte.licencia)),
                      DataCell(Text(reporte.placaTractor)),
                      DataCell(Text(reporte.placaCisterna)),
                    ],
                    // 🔥 LA MAGIA AQUÍ: Al hacer doble clic o tap, devuelve el reporte completo
                    onSelectChanged: (selected) {
                      if (selected != null && selected) {
                        Navigator.pop(context, reporte); // Regresa el objeto seleccionado
                      }
                    },
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}