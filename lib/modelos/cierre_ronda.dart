import '../logica/resultado_cierre.dart';
import 'participante.dart';

class CierreRonda {
  final ResultadoCierre resultado;
  final Participante? beneficiario;
  final DateTime fecha;

  CierreRonda(this.resultado, this.beneficiario, {DateTime? fecha})
      : fecha = fecha ?? DateTime.now();
}
