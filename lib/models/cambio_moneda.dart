import 'moneda.dart';

class CambioMoneda {
  final Moneda moneda;
  final String fecha;
  final double valor;

  CambioMoneda({
    required this.moneda,
    required this.fecha,
    required this.valor,
  });

  factory CambioMoneda.fromJson(Map<String, dynamic> json) {
    return CambioMoneda(
      moneda: Moneda.fromJson(json['moneda']),
      fecha: json['fecha'],
      valor: json['valor'].toDouble(),
    );
  }
}