import 'package:cloud_firestore/cloud_firestore.dart';

class Reserva {
  final String id;
  final String usuarioId;
  final String estacionamentoId;
  final String vagaId;
  final String nomeEstacionamento;
  final String nomeVaga;
  final String dataHoraInicio;
  final String agendamentoData;
  final String agendamentoEntrada;
  final String agendamentoSaida;
  final Timestamp timestampInicio;
  final Timestamp timestampFim;
  final String status;
  final double? valorTotal;
  final String? metodoPagamento;

  Reserva({
    required this.id,
    required this.usuarioId,
    required this.estacionamentoId,
    required this.vagaId,
    required this.nomeEstacionamento,
    required this.nomeVaga,
    required this.dataHoraInicio,
    required this.agendamentoData,
    required this.agendamentoEntrada,
    required this.agendamentoSaida,
    required this.timestampInicio,
    required this.timestampFim,
    required this.status,
    this.valorTotal,
    this.metodoPagamento,
  });

  factory Reserva.fromFirestore(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return Reserva(
      id: snap.id,
      usuarioId: data['usuarioId'] ?? '',
      estacionamentoId: data['estacionamentoId'] ?? '',
      vagaId: data['vagaId'] ?? '',
      nomeEstacionamento: data['nomeEstacionamento'] ?? 'Estacionamento',
      nomeVaga: data['nomeVaga'] ?? 'Vaga',
      dataHoraInicio: data['dataHoraInicio'] ?? '',
      agendamentoData: data['agendamentoData'] ?? '',
      agendamentoEntrada: data['agendamentoEntrada'] ?? '',
      agendamentoSaida: data['agendamentoSaida'] ?? '',
      timestampInicio: (data['timestampInicio'] as Timestamp?) ?? Timestamp.now(),
      timestampFim: (data['timestampFim'] as Timestamp?) ?? Timestamp.now(),
      status: data['status'] ?? 'ativa',
      valorTotal: data['valorTotal']?.toDouble(),
      metodoPagamento: data['metodoPagamento'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'usuarioId': usuarioId,
      'estacionamentoId': estacionamentoId,
      'vagaId': vagaId,
      'nomeEstacionamento': nomeEstacionamento,
      'nomeVaga': nomeVaga,
      'dataHoraInicio': dataHoraInicio,
      'agendamentoData': agendamentoData,
      'agendamentoEntrada': agendamentoEntrada,
      'agendamentoSaida': agendamentoSaida,
      'timestampInicio': timestampInicio,
      'timestampFim': timestampFim,
      'status': status,
      'valorTotal': valorTotal,
      'metodoPagamento': metodoPagamento,
    };
  }
}