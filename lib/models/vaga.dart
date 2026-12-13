import 'package:cloud_firestore/cloud_firestore.dart';

class Vaga {
  final String id;
  final String identificador;
  final String tipo;
  final String status;
  final String? reservadaPor;
  final Timestamp criadoEm;

  Vaga({
    required this.id,
    required this.identificador,
    required this.tipo,
    required this.status,
    this.reservadaPor,
    required this.criadoEm,
  });

  factory Vaga.fromFirestore(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return Vaga(
      id: snap.id,
      identificador: data['identificador'] ?? 'Vaga',
      tipo: data['tipo'] ?? 'carro',
      status: data['status'] ?? 'livre',
      reservadaPor: data['reservadaPor'],
      criadoEm: data['criadoEm'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'identificador': identificador,
      'status': status,
      'tipo': tipo,
      'reservadaPor': reservadaPor,
      'criadoEm': criadoEm,
    };
  }
}