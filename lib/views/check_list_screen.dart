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

  // CATEGORÍA 1  Documentos
  final Map<String, bool> _documentos = {
    'SOAT': false,
    'Tarjeta de propiedad (Tracto/Cisterna)': false,
    'Inspección técnica (Tracto/Cisterna)': false,
    'Licencia de conducir A-IIC/A-IV': false,
    'Plan de contingencia actualizado': false,
  };

  // CATEGORÍA 2 Kit de Emergencia
  final Map<String, bool> _kitEmergencia = {
    'Rombos NFPA y Códigos UN': false,
    'Paños y salchichas absorbentes': false,
    'Extintores PQS (2 de 13.6kg y 1 de 6kg)': false,
    'Conos grandes con cinta reflectiva': false,
    'Traje nivel C antiestático': false,
  };

  // CATEGORÍA 3  Tecnicos
  final Map<String, bool> _estandaresTecnicos = {
    'Luces (Altas, bajas, direccionales, freno)': false,
    'Cinturón de seguridad de 3 puntos': false,
    'Espejos convexos en buen estado': false,
    'Cintas reflectivas y líneas de anclaje': false,
    'Matachispa del tubo de escape': false,
    'Válvulas de fondo neumáticas/manuales': false,
  };

  // CATEGORÍA 4 Botiquin
  final Map<String, bool> _botiquin = {
    'Alcohol 70° (120ml)': false,
    'Algodón 50 gr': false,
    'Agua Oxigenada 120ml': false,
    'Cloruro de Sodio 0.9% (1000ml)': false,
    'Gasa esterilizada fraccionada': false,
  };

  // Lista dinamicaaa de string de obersaviones , pa queno te webes mi king
  final List<TextEditingController> _observacionesControllers = [TextEditingController()];

  @override
  void initState() {
    super.initState();
    // Inicializamos el controlador para 4 pestañas (categorías)
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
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


    Map<String, bool> todosLosChecks = { //unimoss las seciones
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
      checklistConduccion: todosLosChecks, // se envia todo unido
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
    // Loader de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Mapeamos las observaciones dinámicas de la pantalla
    List<String> listaObservaciones = _observacionesControllers
        .map((c) => c.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();

    // 2. LLAMAMOS AL SERVICIO EXTERNO pasando la data de los TextControllers
    bool exito = await ExcelService.exportarReporteCisterna(
      conductor: _conductorController.text.trim(),
      licencia: _licenciaController.text.trim(),
      capacidad: _capacidadController.text.trim(),
      placaTractor: _placaTractorController.text.trim(),
      placaCisterna: _placaCisternaController.text.trim(),
      observaciones: listaObservaciones,
    );

    // Quitamos el indicador de carga
    if (mounted) Navigator.pop(context);

    // Alertas de resultado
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
    // 1. Viajamos a la pantalla del historial y esperamos a que el usuario seleccione algo
    final ReporteModel? reporteSeleccionado = await Navigator.push<ReporteModel>(
      context,
      MaterialPageRoute(builder: (context) => const HistorialScreen()),
    );

    // 2. Si el usuario no seleccionó nada y solo regresó con la flecha, no hacemos nada
    if (reporteSeleccionado == null) return;

    // 3. ¡SI SELECCIONÓ! Rellenamos los controladores y los mapas de checkboxes
    setState(() {
      // Rellenar cabecera textfields
      _conductorController.text = reporteSeleccionado.conductor;
      _licenciaController.text = reporteSeleccionado.licencia;
      _capacidadController.text = reporteSeleccionado.capacidadCisterna;
      _placaTractorController.text = reporteSeleccionado.placaTractor;
      _placaCisternaController.text = reporteSeleccionado.placaCisterna;

      // Rellenar observaciones de forma dinámica
      _observacionesControllers.clear();
      if (reporteSeleccionado.observaciones.isEmpty) {
        _observacionesControllers.add(TextEditingController());
      } else {
        for (var obs in reporteSeleccionado.observaciones) {
          _observacionesControllers.add(TextEditingController(text: obs));
        }
      }

      // REPLICAR LOS CHECKS: Recorremos los mapas actuales y extraemos lo que venía de Firebase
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
        //bton de hisotial
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white),
            tooltip: 'Ver Historial',
            onPressed: _abrirHistorialYCargarDatos, // Esta función la creamos ahorita abajo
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
          _buildHeaderInput(), // Tu cabecera azul fija
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1 Documentos
                PageCategoryWidget(
                  title: 'DOCUMENTOS Y ESTANDARES',
                  datasource: _documentos,
                  onCheckChanged: (key, val) => setState(() => _documentos[key] = val),
                ),

                // 2 Kit Emergencia
                PageCategoryWidget(
                  title: 'KIT DE EMERGENCIA',
                  datasource: _kitEmergencia,
                  onCheckChanged: (key, val) => setState(() => _kitEmergencia[key] = val),
                ),

                // 3    Técnicos
                PageCategoryWidget(
                  title: 'ESTANDARES TECNICOS',
                  datasource: _estandaresTecnicos,
                  onCheckChanged: (key, val) => setState(() => _estandaresTecnicos[key] = val),
                ),

                // 4 Pestaña Botiquín + observacion
                PageCategoryWidget(
                  title: 'BOTIQUIN DE AUXILIOS',
                  datasource: _botiquin,
                  incluirObservaciones: true,
                  observacionesList: _buildObservacionesList(), //  lista dinámica de textos
                  onCheckChanged: (key, val) => setState(() => _botiquin[key] = val),
                ),
              ],
            ),
          ),
        ],
      ),

      floatingActionButton: Row( //agrupamos en un row
        mainAxisAlignment: MainAxisAlignment.end,// ponemos al finalito
        children: [
          //  Exportar
          FloatingActionButton.extended(
            heroTag: 'btnExportar',//tag nesesario pa denteifcar
            onPressed: _exportarAExcel,
            label: const Text('Exportar', style: TextStyle(color: Colors.white)),
            icon: const Icon(Icons.download, color: Colors.white),
            backgroundColor: Colors.green.shade900,
          ),

          const SizedBox(width: 12), //esoaciado

          // Guardar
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



  List<Widget> _buildObservacionesList() {
    List<Widget> list = [];
    for (int i = 0; i < _observacionesControllers.length; i++) {
      list.add(
        Padding(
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
              IconButton(
                icon: const Icon(Icons.add_circle, color: Colors.green),
                onPressed: () => setState(() => _observacionesControllers.add(TextEditingController())),
              )
            ],
          ),
        ),
      );
    }
    return list;
  }
}

