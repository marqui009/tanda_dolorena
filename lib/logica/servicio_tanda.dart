import '../modelos/cierre_ronda.dart';
import '../modelos/participante.dart';
import '../modelos/tanda.dart';
import 'resultado_aportacion.dart';
import 'resultado_cierre.dart';

class ServicioTanda {
  final Tanda tanda;

  ServicioTanda(this.tanda);

  bool haTerminado() => tanda.turnoActual >= tanda.ordenTurnos.length;

  Participante? beneficiarioActual() {
    if (haTerminado()) return null;
    final idBeneficiario = tanda.ordenTurnos[tanda.turnoActual];
    return tanda.participantes.firstWhere((p) => p.id == idBeneficiario);
  }

  List<Participante> participantesSinAportar() {
    if (haTerminado()) return const [];
    return tanda.participantes
        .where(
          (p) =>
              !tanda.aportacionesRondaActual.contains(p.id) &&
              !tanda.faltasRondaActual.contains(p.id),
        )
        .toList();
  }

  ResultadoAportacion registrarAportacion(String idParticipante) {
    if (haTerminado()) return ResultadoAportacion.tandaTerminada;

    final esParticipante = tanda.participantes.any(
      (p) => p.id == idParticipante,
    );
    if (!esParticipante) return ResultadoAportacion.participanteInvalido;

    final yaAporto = tanda.aportacionesRondaActual.contains(idParticipante);
    if (yaAporto) return ResultadoAportacion.yaAporto;

    if (tanda.faltasRondaActual.remove(idParticipante)) {
      _decrementarPendiente(idParticipante);
    }

    tanda.aportacionesRondaActual.add(idParticipante);
    return ResultadoAportacion.registrada;
  }

  /// Marca que un participante faltó a la ronda actual y deberá reponer su
  /// aportación en una ronda posterior, sin bloquear el cierre actual.
  ResultadoAportacion marcarFalta(String idParticipante) {
    if (haTerminado()) return ResultadoAportacion.tandaTerminada;

    final esParticipante = tanda.participantes.any(
      (p) => p.id == idParticipante,
    );
    if (!esParticipante) return ResultadoAportacion.participanteInvalido;

    final yaResuelto =
        tanda.aportacionesRondaActual.contains(idParticipante) ||
        tanda.faltasRondaActual.contains(idParticipante);
    if (yaResuelto) return ResultadoAportacion.yaAporto;

    tanda.faltasRondaActual.add(idParticipante);
    tanda.aportacionesPendientes[idParticipante] =
        (tanda.aportacionesPendientes[idParticipante] ?? 0) + 1;
    return ResultadoAportacion.registrada;
  }

  /// Registra la reposición de una aportación pendiente de una falta previa.
  ResultadoAportacion reponerAportacion(String idParticipante) {
    if (haTerminado()) return ResultadoAportacion.tandaTerminada;

    final esParticipante = tanda.participantes.any(
      (p) => p.id == idParticipante,
    );
    if (!esParticipante) return ResultadoAportacion.participanteInvalido;

    final pendientes = tanda.aportacionesPendientes[idParticipante] ?? 0;
    if (pendientes <= 0) return ResultadoAportacion.yaAporto;

    _decrementarPendiente(idParticipante);
    return ResultadoAportacion.registrada;
  }

  void _decrementarPendiente(String idParticipante) {
    final restantes = (tanda.aportacionesPendientes[idParticipante] ?? 0) - 1;
    if (restantes <= 0) {
      tanda.aportacionesPendientes.remove(idParticipante);
    } else {
      tanda.aportacionesPendientes[idParticipante] = restantes;
    }
  }

  bool puedeCerrarRonda() {
    if (haTerminado()) return false;
    return tanda.participantes.every(
      (p) =>
          tanda.aportacionesRondaActual.contains(p.id) ||
          tanda.faltasRondaActual.contains(p.id),
    );
  }

  CierreRonda cerrarRondaYAvanzar() {
    if (haTerminado()) {
      return CierreRonda(ResultadoCierre.tandaYaTermino, null);
    }

    if (!puedeCerrarRonda()) {
      return CierreRonda(ResultadoCierre.faltanAportaciones, null);
    }

    final idBeneficiario = tanda.ordenTurnos[tanda.turnoActual];
    final beneficiario = tanda.participantes.firstWhere(
      (p) => p.id == idBeneficiario,
    );
    beneficiario.yaRecibioTurno = true;

    tanda.aportacionesRondaActual.clear();
    tanda.faltasRondaActual.clear();
    tanda.turnoActual++;

    final cierre = CierreRonda(ResultadoCierre.rondaCerrada, beneficiario);
    tanda.historialRondas.add(cierre);
    return cierre;
  }
}
