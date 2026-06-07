import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reporte_model.dart';

class ChecklistController {

  final CollectionReference _reportesCollection =
  FirebaseFirestore.instance.collection('reportes_cisternas');

  Future<bool> guardarReporte(ReporteModel reporte) async {
    try {
      await _reportesCollection.add(reporte.toMap());
      return true;
    } catch (e) {
      print("Error al guardar en Firebase: $e");
      return false;
    }
  }

  // Obtener Reportes corregido para que use tu referencia
  Future<List<ReporteModel>> obtenerReportes() async {
    try {
      // 1. Usamos tu variable '_reportesCollection' y ordenamos por el campo 'fecha'
      QuerySnapshot querySnapshot = await _reportesCollection
          .orderBy('fecha', descending: true) // Los más nuevos arriba
          .get();

      // 2. Transformamos los documentos de Firebase a objetos ReporteModel
      List<ReporteModel> listaReportes = querySnapshot.docs.map((doc) {
        // Convertimos la data del documento en un Map
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        // Mapeamos los datos directamente al constructor de tu modelo
        return ReporteModel(
          conductor: data['conductor'] ?? '',
          licencia: data['licencia'] ?? '',
          capacidadCisterna: data['capacidadCisterna'] ?? '',
          placaTractor: data['placaTractor'] ?? '',
          placaCisterna: data['placaCisterna'] ?? '',
          checklistConduccion: Map<String, bool>.from(data['checklistConduccion'] ?? {}),
          checklistCisterna: Map<String, bool>.from(data['checklistCisterna'] ?? {}),
          observaciones: List<String>.from(data['observaciones'] ?? []),
          // Convertimos el Timestamp de Firebase de forma segura a DateTime de Dart
          fecha: (data['fecha'] as Timestamp).toDate(),
        );
      }).toList();

      return listaReportes;
    } catch (e) {
      print("Error al obtener reportes desde Firestore: $e");
      // Si algo falla, devolvemos una lista vacía para no romper el FutureBuilder
      return [];
    }
  }
}