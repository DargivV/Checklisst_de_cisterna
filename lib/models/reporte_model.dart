import 'package:cloud_firestore/cloud_firestore.dart';

class ReporteModel {
  String? id;
  String conductor;
  String licencia;
  String capacidadCisterna;
  String placaTractor;
  String placaCisterna;
  Map<String, bool> checklistConduccion;
  Map<String, bool> checklistCisterna;
  List<String> observaciones;
  DateTime fecha;

  ReporteModel({
    this.id,
    required this.conductor,
    required this.licencia,
    required this.capacidadCisterna,
    required this.placaTractor,
    required this.placaCisterna,
    required this.checklistConduccion,
    required this.checklistCisterna,
    required this.observaciones,
    required this.fecha,
  });
//todo en un map pa meterlo a lfirebasse
  Map<String, dynamic> toMap() {
    return {
      'conductor': conductor,
      'licencia': licencia,
      'capacidadCisterna': capacidadCisterna,
      'placaTractor': placaTractor,
      'placaCisterna': placaCisterna,
      'checklistConduccion': checklistConduccion,
      'checklistCisterna': checklistCisterna,
      'observaciones': observaciones,
      'fecha': Timestamp.fromDate(fecha),
    };
  }
}