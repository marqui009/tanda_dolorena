import 'dart:math';

import 'cierre_ronda.dart';
import 'participante.dart';

class Tanda {
  final List<Participante> participantes;
  final List<String> ordenTurnos;
  final double montoAportacion;
  int turnoActual = 0;
  final Set<String> aportacionesRondaActual = {};
  final Set<String> faltasRondaActual = {};
  final Map<String, int> aportacionesPendientes = {};
  final List<CierreRonda> historialRondas = [];

  Tanda({
    required this.participantes,
    required this.ordenTurnos,
    required this.montoAportacion,
  });

  /// Crea una tanda asignando el orden de turnos al azar (barajado).
  factory Tanda.conOrdenAleatorio({
    required List<Participante> participantes,
    required double montoAportacion,
    Random? random,
  }) {
    final ordenBarajado = participantes.map((p) => p.id).toList();
    ordenBarajado.shuffle(random);
    return Tanda(
      participantes: participantes,
      ordenTurnos: ordenBarajado,
      montoAportacion: montoAportacion,
    );
  }
}
