import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tanda_dolorena/logica/resultado_aportacion.dart';
import 'package:tanda_dolorena/logica/resultado_cierre.dart';
import 'package:tanda_dolorena/logica/servicio_tanda.dart';
import 'package:tanda_dolorena/modelos/participante.dart';
import 'package:tanda_dolorena/modelos/tanda.dart';

Tanda _crearTandaDePrueba() {
  return Tanda(
    participantes: [
      Participante(id: 'p1', nombre: 'Ana'),
      Participante(id: 'p2', nombre: 'Beto'),
      Participante(id: 'p3', nombre: 'Carla'),
    ],
    ordenTurnos: ['p1', 'p2', 'p3'],
    montoAportacion: 200,
  );
}

void main() {
  // RONDA 1 — Registrar una aportación válida
  test('registrar una aportacion valida la agrega a la ronda actual', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);

    final resultado = servicio.registrarAportacion('p1');

    expect(resultado, ResultadoAportacion.registrada);
    expect(tanda.aportacionesRondaActual.contains('p1'), true);
  });

  // RONDA 2 — Rechazar una aportación repetida
  test('un participante no puede aportar dos veces en la misma ronda', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');

    final segundoIntento = servicio.registrarAportacion('p1');

    expect(segundoIntento, ResultadoAportacion.yaAporto);
  });

  // RONDA 3 — Rechazar aportaciones de quien no es participante
  test('alguien que no pertenece a la tanda no puede aportar', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);

    final resultado = servicio.registrarAportacion('desconocido');

    expect(resultado, ResultadoAportacion.participanteInvalido);
  });

  // RONDA 4 — Detectar cuándo todos ya aportaron
  test('puedeCerrarRonda es falso si falta algun participante por aportar', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');
    servicio.registrarAportacion('p2');

    expect(servicio.puedeCerrarRonda(), false);
  });

  test('puedeCerrarRonda es verdadero cuando todos ya aportaron', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');
    servicio.registrarAportacion('p2');
    servicio.registrarAportacion('p3');

    expect(servicio.puedeCerrarRonda(), true);
  });

  // RONDA 5 — Cerrar la ronda y entregar el turno
  test('cerrar la ronda entrega el turno al beneficiario y avanza', () {
    final tanda = _crearTandaDePrueba(); // orden: p1, p2, p3
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');
    servicio.registrarAportacion('p2');
    servicio.registrarAportacion('p3');

    final cierre = servicio.cerrarRondaYAvanzar();

    expect(cierre.resultado, ResultadoCierre.rondaCerrada);
    expect(cierre.beneficiario!.id, 'p1');
    expect(
      tanda.participantes.firstWhere((p) => p.id == 'p1').yaRecibioTurno,
      true,
    );
    expect(tanda.turnoActual, 1);
    expect(tanda.aportacionesRondaActual.isEmpty, true);
  });

  // RONDA 6 — No cerrar la ronda si faltan aportaciones
  test('no se puede cerrar la ronda si algun participante no ha aportado', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    servicio.registrarAportacion('p1');
    servicio.registrarAportacion('p2'); // p3 no aporta

    final cierre = servicio.cerrarRondaYAvanzar();

    expect(cierre.resultado, ResultadoCierre.faltanAportaciones);
    expect(cierre.beneficiario, isNull);
    expect(tanda.turnoActual, 0); // no debio avanzar
  });

  // RONDA 7 — Detectar cuándo la tanda ha terminado
  test('haTerminado es falso mientras queden turnos pendientes', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    expect(servicio.haTerminado(), false);
  });

  test('haTerminado es verdadero cuando todos ya recibieron su turno', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    for (var i = 0; i < 3; i++) {
      servicio.registrarAportacion('p1');
      servicio.registrarAportacion('p2');
      servicio.registrarAportacion('p3');
      servicio.cerrarRondaYAvanzar();
    }
    expect(servicio.haTerminado(), true);
  });

  test('no se puede aportar una vez que la tanda ha terminado', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    for (var i = 0; i < 3; i++) {
      servicio.registrarAportacion('p1');
      servicio.registrarAportacion('p2');
      servicio.registrarAportacion('p3');
      servicio.cerrarRondaYAvanzar();
    }

    final resultado = servicio.registrarAportacion('p1');

    expect(resultado, ResultadoAportacion.tandaTerminada);
  });

  test('no se puede cerrar otra ronda cuando la tanda ya termino', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    for (var i = 0; i < 3; i++) {
      servicio.registrarAportacion('p1');
      servicio.registrarAportacion('p2');
      servicio.registrarAportacion('p3');
      servicio.cerrarRondaYAvanzar();
    }

    final cierre = servicio.cerrarRondaYAvanzar();

    expect(cierre.resultado, ResultadoCierre.tandaYaTermino);
    expect(cierre.beneficiario, isNull);
  });

  // 4. Prueba de integración: una tanda completa de principio a fin
  test('simulacion completa: 3 vecinas completan una tanda de principio a fin',
      () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);
    final beneficiarios = <String>[];

    while (!servicio.haTerminado()) {
      for (final p in tanda.participantes) {
        servicio.registrarAportacion(p.id);
      }
      final cierre = servicio.cerrarRondaYAvanzar();
      beneficiarios.add(cierre.beneficiario!.id);
    }

    expect(beneficiarios, ['p1', 'p2', 'p3']);
    expect(tanda.participantes.every((p) => p.yaRecibioTurno), true);
    expect(
      servicio.registrarAportacion('p1'),
      ResultadoAportacion.tandaTerminada,
    );
  });

  // 8. Reto de extensión: orden de turnos barajado al azar
  test(
    'con orden aleatorio cada participante recibe su turno exactamente una vez',
    () {
      final tanda = Tanda.conOrdenAleatorio(
        participantes: [
          Participante(id: 'p1', nombre: 'Ana'),
          Participante(id: 'p2', nombre: 'Beto'),
          Participante(id: 'p3', nombre: 'Carla'),
          Participante(id: 'p4', nombre: 'Diego'),
        ],
        montoAportacion: 200,
        random: Random(42),
      );
      final servicio = ServicioTanda(tanda);
      final beneficiarios = <String>[];

      while (!servicio.haTerminado()) {
        for (final p in tanda.participantes) {
          servicio.registrarAportacion(p.id);
        }
        final cierre = servicio.cerrarRondaYAvanzar();
        expect(cierre.resultado, ResultadoCierre.rondaCerrada);
        beneficiarios.add(cierre.beneficiario!.id);
      }

      expect(beneficiarios.length, tanda.participantes.length);
      expect(beneficiarios.toSet(), {'p1', 'p2', 'p3', 'p4'});
      expect(beneficiarios, tanda.ordenTurnos);
      expect(tanda.participantes.every((p) => p.yaRecibioTurno), true);
    },
  );

  // 8. Extensión: historial de rondas cerradas
  test('el historial guarda cada ronda cerrada con su beneficiario y fecha', () {
    final tanda = _crearTandaDePrueba();
    final servicio = ServicioTanda(tanda);

    for (var i = 0; i < 2; i++) {
      for (final p in tanda.participantes) {
        servicio.registrarAportacion(p.id);
      }
      servicio.cerrarRondaYAvanzar();
    }

    expect(tanda.historialRondas.length, 2);
    expect(tanda.historialRondas[0].beneficiario!.id, 'p1');
    expect(tanda.historialRondas[1].beneficiario!.id, 'p2');
    expect(tanda.historialRondas[0].fecha, isA<DateTime>());
  });

  // 8. Extensión: falta con reposición en la siguiente ronda
  test(
    'un participante puede faltar a una ronda sin bloquear cierre y reponer luego',
    () {
      final tanda = _crearTandaDePrueba();
      final servicio = ServicioTanda(tanda);

      servicio.registrarAportacion('p1');
      servicio.registrarAportacion('p2');
      final falta = servicio.marcarFalta('p3');

      expect(falta, ResultadoAportacion.registrada);
      expect(tanda.aportacionesPendientes['p3'], 1);
      expect(servicio.puedeCerrarRonda(), true);

      final cierre = servicio.cerrarRondaYAvanzar();
      expect(cierre.resultado, ResultadoCierre.rondaCerrada);
      expect(tanda.turnoActual, 1);

      final reposicion = servicio.reponerAportacion('p3');
      expect(reposicion, ResultadoAportacion.registrada);
      expect(tanda.aportacionesPendientes.containsKey('p3'), false);
    },
  );
}
