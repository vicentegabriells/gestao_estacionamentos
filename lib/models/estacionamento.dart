import 'package:cloud_firestore/cloud_firestore.dart';

class Estacionamento {
  final String id;
  final String nome;
  final String endereco;
  final double precoHora;
  final GeoPoint localizacao;
  final Map<String, dynamic> tarifas;
  final Timestamp criadoEm;

  Estacionamento({
    required this.id,
    required this.nome,
    required this.endereco,
    required this.precoHora,
    required this.localizacao,
    required this.tarifas,
    required this.criadoEm,
  });

  factory Estacionamento.fromFirestore(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;
    return Estacionamento(
      id: snap.id,
      nome: data['nome'] ?? '',
      endereco: data['endereco'] ?? '',
      precoHora: (data['tarifas']?['hora'] ?? 0.0).toDouble(),
      localizacao: data['localizacao'] ?? GeoPoint(0, 0),
      tarifas: data['tarifas'] ?? {},
      criadoEm: data['criadoEm'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'nome': nome,
      'endereco': endereco,
      'tarifas': tarifas,
      'localizacao': localizacao,
      'criadoEm': criadoEm,
    };
  }
}