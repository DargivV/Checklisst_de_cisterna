import 'package:examensisterna/controllers/exel_controller.dart';
import 'package:examensisterna/views/historial_screen.dart';
import 'package:examensisterna/views/wiget/page_category_widget.dart';
import 'package:flutter/material.dart';
import '../models/reporte_model.dart';
import '../controllers/checklist_controller.dart';

class CheckListScreen extends StatefulWidget {
  const CheckListScreen({super.key});

  @override
  State<CheckListScreen> createState() => _CheckListScreenState();
}

class _CheckListScreenState extends State<CheckListScreen> with SingleTickerProviderStateMixin {
  final ChecklistController _controller = ChecklistController();
  late TabController _tabController;

  // Controladores de la Cabecera
  final TextEditingController _conductorController = TextEditingController();
  final TextEditingController _licenciaController = TextEditingController();
  final TextEditingController _capacidadController = TextEditingController();
  final TextEditingController _placaTractorController = TextEditingController();
  final TextEditingController _placaCisternaController = TextEditingController();

  // 🔥 CATEGORÍA 1: Estándares Documentarios (Adecuado con las 16 opciones reales)
  final Map<String, bool> _documentos = {
    '1. Folder de documentos': false,
    '2. Tabla de aforo': false,
    '3. SOAT': false,
    '4. Tarjeta de propiedad de Tracto / Cisterna': false,
    '5. Inspección técnica de Tracto / Cisterna': false,
    '6. Licencia de conducir A-IIC/A-IV': false,
    '7. Plan de contingencia actualizado (Anual)': false,
    '8. Cartilla de respuesta a emergencia / MSDS': false,
    '9. Póliza de Seguros vigente y resp. civil': false,
    '10. SCTR Pensión y Salud / Seguro Vida Ley': false,
    '11. Examen Médico vigente': false,
    '12. Certificado Cursos (LCI, PC, PA, MD, MP)': false,
    '13. Certificado Extintores': false,
    '14. Ficha de Registro (DGH)': false,
    '15. Certificado de Hermeticidad': false,
    '16. Certificado de Cubicación': false,
  };

  // 🔥 CATEGORÍA 2: Kit de Emergencia (Adecuado con las 22 opciones reales)
  final Map<String, bool> _kitEmergencia = {
    '1. Circulina ámbar (a)': false,
    '2. EPP\'s en buen estado': false,
    '3. Rombos NFPA, Pictóricos y Códigos UN': false,
    '4. 50 Paños absorbentes': false,
    '5. 02 Salchichas absorbentes': false,
    '6. 05 Almohadillas absorbentes': false,
    '7. 03 Extintores PQS (2 de 13.6 kg y 1 de 6 kg)': false,
    '8. 01 Rollo de cinta perimétrica amarilla': false,
    '9. 01 Rollo de cinta acero, parchados': false,
    '10. 03 Conos grandes (70cm x 10cm) reflectivos': false,
    '11. 01 Maletín, parchado tanques y tuberías': false,
    '12. Traje nivel C antiestático (tyvek)': false,
    '13. 01 Máscara protec. nasal, 02 filtros comb.': false,
    '14. Paletas tránsito (Pare rojo / Siga verde)': false,
    '15. Pala y pico antichispa (aluminio o bronce)': false,
    '16. 10 bolsas plásticas o sacos para residuos': false,
    '17. 02 Pares de guantes cuero neoprene': false,
    '18. 01 Linterna Antiexplosión con pilas repuesto': false,
    '19. 01 Kit de llaves auxilio mecánico': false,
    '20. 02 Cables cocodrilo, terminal rojo y verde': false,
    '21. 01 Cable Remolcador 1" grosor 5m largo': false,
    '22. 01 Gata hidr., palancas, llave ruedas y manguera': false,
  };

  // 🔥 CATEGORÍA 3: Estándares Técnicos (Adecuado con las 30 opciones reales)
  final Map<String, bool> _estandaresTecnicos = {
    '1. Llantas (Cocada 3mm Costa / 4mm Sierra + Repuesto)': false,
    '2. Todas las llantas posteriores son duales': false,
    '3. Trabatuerca en todas las llantas': false,
    '4. Medidor de presión para llantas operativo': false,
    '5. Sin recauches o con recauches en llantas traseras': false,
    '6. Luces: Altas y bajas / Direcc. y emergencia': false,
    '7. Laterales / Luz de freno': false,
    '8. Tercera Luz de Freno (parte sup. trasera)': false,
    '9. Cinturón de Seguridad de 3 puntos retráctiles': false,
    '10. Funcionamiento de Limpiaparabrisas y rociador': false,
    '11. Espejos Convexos en buen estado': false,
    '12. Cintas Reflectivas, barandas y líneas anclaje': false,
    '13. Matachispa del tubo de escape en buen estado': false,
    '14. Escalera hacia tapa manhole antideslizante': false,
    '15. Tapas de los Manholes': false,
    '16. Interruptor eléctrico Central operativo': false,
    '17. Tapas de válvulas de descarga con cadena': false,
    '18. Válvulas de Fondo (neumáticas y manuales)': false,
    '19. Break de freno (Operativo)': false,
    '20. GPS con señal verificar en plataforma': false,
    '21. Alarma de retroceso / Bocina': false,
    '22. 01 Manguera Descarga 4" x 6m / Empaquetaduras': false,
    '23. 01 Manguera recup. gases 3" x 6m': false,
    '24. Equipos de Comunicación (Celular/Radio)': false,
    '25. 01 Reductor de 6 a 4" (cabeza chancho)': false,
    '26. 01 Codo visor para descarga con empaquetadura': false,
    '27. 02 Tacos gata hidr. y 02 tacos tipo cuña': false,
    '28. Ropa impermeable para lluvia (c)': false,
    '29. 01 Arnés 3 puntas, 02 líneas vida s/absorbedor': false,
    '30. Letrero "Descarga de combustible" (>=40cm)': false,
  };

  // 🔥 CATEGORÍA 4: Botiquín de Primeros Auxilios (Adecuado con las 19 opciones reales)
  final Map<String, bool> _botiquin = {
    '1. Frasco Alcohol 70% - 120ml': false,
    '2. Paquete de Algodón 50 gr': false,
    '3. Frasco de Agua Oxigenada 120ml': false,
    '4. 5 Bajan lenguas individuales selladas': false,
    '5. 1 Cloruro de Sodio 0.9% 1000ml': false,
    '6. 1 Silverdiazina Crema / Sulfadiazina plata': false,
    '7. 1 Yodopovidona 7.5% 120ml': false,
    '8. 1 Esparadrapo 2.5 cm x 5 mts': false,
    '9. 20 Bandas adhesivas (Curitas)': false,
    '10. 1 Vendas Elásticas 4" x 5 yardas': false,
    '11. 1 Vendas Elásticas 3" x 5 yardas': false,
    '12. 1 Tijera Punta Roma mediana': false,
    '13. 1 Termómetro': false,
    '14. 2 Guantes quirúrgicos 7.5 (pares)': false,
    '15. 3 Mascarillas descartables': false,
    '16. 10 Gasa esterilizada fraccionada 10x10cm': false,
    '17. 2 Apósito 10 x 10': false,
    '18. 1 Cabestrillo Inmovilizador para brazo': false,
    '19. 1 Jabón o solución antiséptica': false,
  };

  final List<TextEditingController> _observacionesControllers = [TextEditingController()];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _conductorController.dispose();
    _licenciaController.dispose();
    _capacidadController.dispose();
    _placaTractorController.dispose();
    _placaCisternaController.dispose();
    for (var c in _observacionesControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _procesarGuardado() async {
    if (_conductorController.text.isEmpty || _placaTractorController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por fa, ingresa los datos del conductor y placas.')),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    List<String> listaObservaciones = _observacionesControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    Map<String, bool> todosLosChecks = {
      ..._documentos,
      ..._kitEmergencia,
      ..._estandaresTecnicos,
      ..._botiquin,
    };

    ReporteModel nuevoReporte = ReporteModel(
      conductor: _conductorController.text.trim(),
      licencia: _licenciaController.text.trim(),
      capacidadCisterna: _capacidadController.text.trim(),
      placaTractor: _placaTractorController.text.trim(),
      placaCisterna: _placaCisternaController.text.trim(),
      checklistConduccion: todosLosChecks,
      checklistCisterna: {},
      observaciones: listaObservaciones,
      fecha: DateTime.now(),
    );

    bool exito = await _controller.guardarReporte(nuevoReporte);
    if (mounted) Navigator.pop(context);

    if (exito) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Checklist guardado con éxito!'), backgroundColor: Colors.green),
        );
      }
    }
  }

  Future<void> _exportarAExcel() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    List<String> listaObservaciones = _observacionesControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    bool exito = await ExcelService.exportarReporteCisterna(
      conductor: _conductorController.text.trim(),
      licencia: _licenciaController.text.trim(),
      capacidad: _capacidadController.text.trim(),
      placaTractor: _placaTractorController.text.trim(),
      placaCisterna: _placaCisternaController.text.trim(),
      observaciones: listaObservaciones,
    );

    if (mounted) Navigator.pop(context);

    if (exito) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('¡Excel generado y compartido con éxito!'), backgroundColor: Colors.green),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al generar el archivo Excel.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _abrirHistorialYCargarDatos() async {
    final ReporteModel? reporteSeleccionado = await Navigator.push<ReporteModel>(
      context,
      MaterialPageRoute(builder: (context) => const HistorialScreen()),
    );

    if (reporteSeleccionado == null) return;

    setState(() {
      _conductorController.text = reporteSeleccionado.conductor;
      _licenciaController.text = reporteSeleccionado.licencia;
      _capacidadController.text = reporteSeleccionado.capacidadCisterna;
      _placaTractorController.text = reporteSeleccionado.placaTractor;
      _placaCisternaController.text = reporteSeleccionado.placaCisterna;

      _observacionesControllers.clear();
      if (reporteSeleccionado.observaciones.isEmpty) {
        _observacionesControllers.add(TextEditingController());
      } else {
        for (var obs in reporteSeleccionado.observaciones) {
          _observacionesControllers.add(TextEditingController(text: obs));
        }
      }

      Map<String, bool> checksRemotos = reporteSeleccionado.checklistConduccion;

      _documentos.forEach((key, _) {
        if (checksRemotos.containsKey(key)) _documentos[key] = checksRemotos[key]!;
      });

      _kitEmergencia.forEach((key, _) {
        if (checksRemotos.containsKey(key)) _kitEmergencia[key] = checksRemotos[key]!;
      });

      _estandaresTecnicos.forEach((key, _) {
        if (checksRemotos.containsKey(key)) _estandaresTecnicos[key] = checksRemotos[key]!;
      });

      _botiquin.forEach((key, _) {
        if (checksRemotos.containsKey(key)) _botiquin[key] = checksRemotos[key]!;
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Formulario restaurado con éxito'), backgroundColor: Colors.blue),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F4),
      appBar: AppBar(
        title: const Text('Checklist Camión Cisterna', style: TextStyle(color: Colors.white, fontSize: 18)),
        backgroundColor: Colors.blue.shade900,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'Ver Historial',
            onPressed: _abrirHistorialYCargarDatos,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: '1. Documentos'),
            Tab(text: '2. Kit Emergencia'),
            Tab(text: '3. Técnicos'),
            Tab(text: '4. Botiquín'),
          ],
        ),
      ),
      body: Column(
        children: [
          _buildHeaderInput(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                PageCategoryWidget(
                  title: 'DOCUMENTOS Y ESTANDARES',
                  datasource: _documentos,
                  onCheckChanged: (key, val) => setState(() => _documentos[key] = val),
                ),
                PageCategoryWidget(
                  title: 'KIT DE EMERGENCIA',
                  datasource: _kitEmergencia,
                  onCheckChanged: (key, val) => setState(() => _kitEmergencia[key] = val),
                ),
                PageCategoryWidget(
                  title: 'ESTANDARES TECNICOS',
                  datasource: _estandaresTecnicos,
                  onCheckChanged: (key, val) => setState(() => _estandaresTecnicos[key] = val),
                ),
                PageCategoryWidget(
                  title: 'BOTIQUIN DE AUXILIOS',
                  datasource: _botiquin,
                  incluirObservaciones: true,
                  observacionesList: [ _buildObservacionesList() ],
                  onCheckChanged: (key, val) => setState(() => _botiquin[key] = val),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'btnExportar',
            onPressed: _exportarAExcel,
            label: const Text('Exportar', style: TextStyle(color: Colors.white)),
            icon: const Icon(Icons.download, color: Colors.white),
            backgroundColor: Colors.green.shade900,
          ),
          const SizedBox(width: 12),
          FloatingActionButton.extended(
            heroTag: 'btnGuardar',
            onPressed: _procesarGuardado,
            label: const Text('Guardar', style: TextStyle(color: Colors.white)),
            icon: const Icon(Icons.cloud_upload, color: Colors.white),
            backgroundColor: Colors.blue.shade900,
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      color: Colors.blue.shade800,
      child: Column(
        children: [
          _inputHeaderField(_conductorController, 'Conductor', Icons.person),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _inputHeaderField(_licenciaController, 'Licencia', Icons.badge)),
              const SizedBox(width: 8),
              Expanded(child: _inputHeaderField(_capacidadController, 'Capacidad', Icons.line_weight)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _inputHeaderField(_placaTractorController, 'Placa Tracto', Icons.local_shipping)),
              const SizedBox(width: 8),
              Expanded(child: _inputHeaderField(_placaCisternaController, 'Placa Cisterna', Icons.rv_hookup)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _inputHeaderField(TextEditingController controller, String hint, IconData icon) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 13),
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: const TextStyle(color: Colors.white70, fontSize: 12),
        prefixIcon: Icon(icon, color: Colors.white70, size: 18),
        filled: true,
        fillColor: Colors.white.withOpacity(0.12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
      ),
    );
  }

  Widget _buildObservacionesList() {
    return Column(
      children: List.generate(_observacionesControllers.length, (i) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _observacionesControllers[i],
                  decoration: InputDecoration(
                    hintText: 'Observación...',
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.6),
                    border: const OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 5),
              // Botón dinámico: si es el último pone un "+", si es antiguo puede ser para remover
              IconButton(
                icon: Icon(
                  i == _observacionesControllers.length - 1 ? Icons.add_circle : Icons.remove_circle,
                  color: i == _observacionesControllers.length - 1 ? Colors.green : Colors.red,
                ),
                onPressed: () {
                  setState(() {
                    if (i == _observacionesControllers.length - 1) {
                      _observacionesControllers.add(TextEditingController());
                    } else {
                      _observacionesControllers[i].dispose();
                      _observacionesControllers.removeAt(i);
                    }
                  });
                },
              )
            ],
          ),
        );
      }),
    );
  }
}