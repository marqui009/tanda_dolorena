import 'package:flutter/material.dart';

import '../logica/resultado_cierre.dart';
import '../logica/servicio_tanda.dart';
import '../modelos/participante.dart';
import '../modelos/tanda.dart';

class TandaScreen extends StatefulWidget {
  const TandaScreen({super.key});

  @override
  State<TandaScreen> createState() => _TandaScreenState();
}

class _TandaScreenState extends State<TandaScreen>
    with SingleTickerProviderStateMixin {
  late Tanda _tanda;
  late ServicioTanda _servicio;
  late final AnimationController _pulsoController;
  late final Animation<double> _pulsoAnimation;

  @override
  void initState() {
    super.initState();
    _inicializarTanda(aleatorio: false);
    _pulsoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulsoAnimation = Tween<double>(begin: 0.95, end: 1.08).animate(
      CurvedAnimation(parent: _pulsoController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulsoController.dispose();
    super.dispose();
  }

  void _inicializarTanda({required bool aleatorio}) {
    final participantes = [
      Participante(id: 'p1', nombre: 'Ana'),
      Participante(id: 'p2', nombre: 'Beto'),
      Participante(id: 'p3', nombre: 'Carla'),
      Participante(id: 'p4', nombre: 'Diego'),
    ];
    _tanda = aleatorio
        ? Tanda.conOrdenAleatorio(
            participantes: participantes,
            montoAportacion: 200,
          )
        : Tanda(
            participantes: participantes,
            ordenTurnos: ['p1', 'p2', 'p3', 'p4'],
            montoAportacion: 200,
          );
    _servicio = ServicioTanda(_tanda);
  }

  void _aportar(String idParticipante) {
    setState(() => _servicio.registrarAportacion(idParticipante));
  }

  void _marcarFalta(String idParticipante) {
    setState(() => _servicio.marcarFalta(idParticipante));
  }

  void _reponer(String idParticipante) {
    setState(() => _servicio.reponerAportacion(idParticipante));
  }

  void _reiniciarTanda({required bool aleatorio}) {
    setState(() => _inicializarTanda(aleatorio: aleatorio));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          aleatorio
              ? 'Nueva tanda iniciada con orden de turnos barajado.'
              : 'Tanda reiniciada con el orden original.',
        ),
      ),
    );
  }

  void _mostrarHistorial() {
    showDialog<void>(
      context: context,
      builder: (context) {
        final historial = _tanda.historialRondas;
        return AlertDialog(
          title: const Text('Historial de rondas'),
          content: historial.isEmpty
              ? const Text('Todavía no se ha cerrado ninguna ronda.')
              : SizedBox(
                  width: double.maxFinite,
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: historial.length,
                    separatorBuilder: (_, _) => const Divider(),
                    itemBuilder: (context, index) {
                      final cierre = historial[index];
                      final f = cierre.fecha;
                      final fechaTexto =
                          '${f.day.toString().padLeft(2, '0')}/${f.month.toString().padLeft(2, '0')}/${f.year} '
                          '${f.hour.toString().padLeft(2, '0')}:${f.minute.toString().padLeft(2, '0')}';
                      return ListTile(
                        dense: true,
                        leading: CircleAvatar(child: Text('${index + 1}')),
                        title: Text(cierre.beneficiario?.nombre ?? '-'),
                        subtitle: Text(fechaTexto),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cerrar'),
            ),
          ],
        );
      },
    );
  }

  void _cerrarRonda() {
    final cierre = _servicio.cerrarRondaYAvanzar();
    if (cierre.resultado == ResultadoCierre.tandaYaTermino) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('La tanda ya terminó.')),
      );
      return;
    }
    if (cierre.resultado == ResultadoCierre.faltanAportaciones) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Todavía faltan vecinos por aportar.')),
      );
      return;
    }

    setState(() {});
    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'beneficiario',
      transitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
      transitionBuilder: (context, anim1, anim2, child) {
        return ScaleTransition(
          scale: CurvedAnimation(parent: anim1, curve: Curves.elasticOut),
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              title: const Text('Turno entregado'),
              content: Text(
                '¡Le tocó a ${cierre.beneficiario!.nombre} esta ronda!',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cerrar'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final terminada = _servicio.haTerminado();
    final beneficiario = _servicio.beneficiarioActual();
    final totalAportado = _tanda.aportacionesRondaActual.length;
    final totalFaltas = _tanda.faltasRondaActual.length;
    final totalResuelto = totalAportado + totalFaltas;
    final totalParticipantes = _tanda.participantes.length;
    final montoTotalRonda = _tanda.montoAportacion * totalParticipantes;

    // Mostrar los vecinos respetando el orden acordado de turnos.
    final participantesOrdenados = _tanda.ordenTurnos
        .map((id) => _tanda.participantes.firstWhere((p) => p.id == id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tanda Doloreña'),
        actions: [
          IconButton(
            tooltip: 'Historial de rondas',
            onPressed: _mostrarHistorial,
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Barajar turnos y reiniciar',
            onPressed: () => _reiniciarTanda(aleatorio: true),
            icon: const Icon(Icons.shuffle),
          ),
          IconButton(
            tooltip: 'Reiniciar tanda',
            onPressed: () => _reiniciarTanda(aleatorio: false),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            terminada
                ? '¡Tanda terminada! Todos recibieron su turno'
                : 'Ronda actual: ${_tanda.turnoActual + 1} de ${_tanda.ordenTurnos.length}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Aportación: \$${_tanda.montoAportacion.toStringAsFixed(0)} por vecino · Bolsa: \$${montoTotalRonda.toStringAsFixed(0)}',
            style: TextStyle(color: Colors.grey.shade700),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(
              begin: 0,
              end: terminada
                  ? 1
                  : (totalParticipantes == 0
                        ? 0
                        : totalResuelto / totalParticipantes),
            ),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutCubic,
            builder: (context, valor, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: valor, minHeight: 10),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            terminada
                ? 'Ciclo completado (${_tanda.historialRondas.length} rondas entregadas)'
                : '$totalAportado de $totalParticipantes vecinos ya aportaron'
                    '${totalFaltas > 0 ? ' ($totalFaltas con falta)' : ''}',
          ),
          const SizedBox(height: 20),
          ...participantesOrdenados.map((participante) {
            final esTurnoActual =
                beneficiario != null && beneficiario.id == participante.id;
            final yaAporto = _tanda.aportacionesRondaActual.contains(
              participante.id,
            );
            final faltoRonda = _tanda.faltasRondaActual.contains(
              participante.id,
            );
            final pendientes =
                _tanda.aportacionesPendientes[participante.id] ?? 0;

            return AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: esTurnoActual
                    ? Colors.amber.shade100
                    : Colors.grey.shade100,
                border: Border.all(
                  color: esTurnoActual ? Colors.amber : Colors.grey.shade300,
                  width: esTurnoActual ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    participante.yaRecibioTurno
                        ? Icons.check_circle
                        : Icons.person,
                    color: participante.yaRecibioTurno
                        ? Colors.green
                        : Colors.indigo,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          participante.nombre,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        if (pendientes > 0)
                          Text(
                            'Debe $pendientes reposición${pendientes > 1 ? 'es' : ''}',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (esTurnoActual)
                    ScaleTransition(
                      scale: _pulsoAnimation,
                      child: const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Text(
                          'Turno actual',
                          style: TextStyle(
                            color: Colors.deepOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  if (!terminada && pendientes > 0 && !faltoRonda)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: TextButton(
                        onPressed: () => _reponer(participante.id),
                        child: const Text('Reponer'),
                      ),
                    ),
                  if (!terminada && !yaAporto && !faltoRonda)
                    IconButton(
                      tooltip: 'Marcar falta en esta ronda',
                      onPressed: () => _marcarFalta(participante.id),
                      icon: const Icon(
                        Icons.event_busy,
                        size: 20,
                        color: Colors.orange,
                      ),
                    ),
                  OutlinedButton(
                    onPressed: (terminada || yaAporto)
                        ? null
                        : () => _aportar(participante.id),
                    child: Text(
                      yaAporto
                          ? 'Aportó'
                          : (faltoRonda ? 'Pagar ahora' : 'Aportar'),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: terminada ? null : _cerrarRonda,
            icon: const Icon(Icons.emoji_events),
            label: Text(
              terminada
                  ? 'Tanda finalizada'
                  : 'Cerrar ronda y entregar turno',
            ),
          ),
        ],
      ),
    );
  }
}
