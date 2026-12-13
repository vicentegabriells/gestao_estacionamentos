class FirebaseCollectionPaths {
  FirebaseCollectionPaths._();

  static const String estacionamentos = 'estacionamentos';
  static const String vagas = 'vagas';
  static const String reservas = 'reservas';
  static const String usuarios = 'usuarios';
  static const String multas = 'multas';

  static String estacionamentoVagas(String estacionamentoId) =>
      '$estacionamentos/$estacionamentoId/vagas';

  static String reservaDoc(String reservaId) => '$reservas/$reservaId';
}