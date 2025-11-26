import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/moneda.dart';
import '../models/cambio_moneda.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  List<Moneda> _monedas = [];
  Moneda? _monedaSeleccionada;
  DateTime? _fechaDesde;
  DateTime? _fechaHasta;
  List<CambioMoneda> _cambios = [];
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarMonedas();
  }

  Future<void> _cargarMonedas() async {
    try {
      final monedas = await ApiService.getMonedas();
      setState(() {
        _monedas = monedas;
      });
    } catch (e) {
      _mostrarError('Error al cargar monedas: $e');
    }
  }

  Future<void> _consultarCambios() async {
    if (_monedaSeleccionada == null) {
      _mostrarError('Seleccione una moneda');
      return;
    }
    if (_fechaDesde == null || _fechaHasta == null) {
      _mostrarError('Seleccione ambas fechas');
      return;
    }

    setState(() {
      _cargando = true;
      _cambios = [];
    });

    try {
      final cambios = await ApiService.getCambiosPorPeriodo(
        _monedaSeleccionada!.id,
        _formatearFecha(_fechaDesde!),
        _formatearFecha(_fechaHasta!),
      );
      setState(() {
        _cambios = cambios;
      });
    } catch (e) {
      _mostrarError('Error al consultar cambios: $e');
    } finally {
      setState(() {
        _cargando = false;
      });
    }
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje)),
    );
  }

  Future<void> _seleccionarFecha(bool esDesde) async {
    final fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (fechaSeleccionada != null) {
      setState(() {
        if (esDesde) {
          _fechaDesde = fechaSeleccionada;
        } else {
          _fechaHasta = fechaSeleccionada;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de Cambios de Moneda'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Selector de moneda
            DropdownButton<Moneda>(
              value: _monedaSeleccionada,
              hint: const Text('Seleccione una moneda'),
              items: _monedas.map((Moneda moneda) {
                return DropdownMenuItem<Moneda>(
                  value: moneda,
                  child: Text('${moneda.nombre} (${moneda.sigla})'),
                );
              }).toList(),
              onChanged: (Moneda? nuevaMoneda) {
                setState(() {
                  _monedaSeleccionada = nuevaMoneda;
                });
              },
            ),
            const SizedBox(height: 20),
            
            // Selector de fechas
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Desde:'),
                      ElevatedButton(
                        onPressed: () => _seleccionarFecha(true),
                        child: Text(_fechaDesde == null 
                            ? 'Seleccionar fecha' 
                            : _formatearFecha(_fechaDesde!)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Hasta:'),
                      ElevatedButton(
                        onPressed: () => _seleccionarFecha(false),
                        child: Text(_fechaHasta == null 
                            ? 'Seleccionar fecha' 
                            : _formatearFecha(_fechaHasta!)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Botón consultar
            _cargando
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _consultarCambios,
                    child: const Text('Consultar Cambios'),
                  ),
            const SizedBox(height: 20),
            
            // Lista de resultados
            Expanded(
              child: _cambios.isEmpty
                  ? const Center(child: Text('No hay resultados'))
                  : ListView.builder(
                      itemCount: _cambios.length,
                      itemBuilder: (context, index) {
                        final cambio = _cambios[index];
                        return ListTile(
                          title: Text('Fecha: ${cambio.fecha}'),
                          subtitle: Text('Valor: ${cambio.valor}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}