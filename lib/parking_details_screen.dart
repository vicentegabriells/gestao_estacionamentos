import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart'; 
import 'package:provider/provider.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';
import 'package:gestao_estacionamentos/theme_provider.dart';

class ParkingDetailsScreen extends StatelessWidget {
  final String estacionamentoId; 
  final Map<String, dynamic> dadosEstacionamento; 

  const ParkingDetailsScreen({
    super.key,
    required this.estacionamentoId,
    required this.dadosEstacionamento,
  });

  Future<void> _abrirMapa(BuildContext context) async {
    GeoPoint? ponto = dadosEstacionamento['localizacao'];

    if (ponto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Localização não disponível.")),
      );
      return;
    }

    final double lat = ponto.latitude;
    final double lng = ponto.longitude;

    final Uri googleMapsUrl = Uri.parse("google.navigation:q=$lat,$lng&mode=d");

    if (!await launchUrl(googleMapsUrl)) {
      final Uri webUrl = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
      if (!await launchUrl(webUrl, mode: LaunchMode.externalApplication)) {
         if (context.mounted) {
           ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text("Não foi possível abrir o mapa.")),
           );
         }
      }
    }
  }

  Future<void> _confirmarReserva(BuildContext context, String vagaId, String nomeVaga, String statusAtual, bool isDark) async {
    DateTime agora = DateTime.now();
    
    final Color dialogBackground = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color dialogTitleColor = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color dialogContentColor = isDark ? AppColors.textMuted : AppColors.textMutedLight;
    final Color primaryColor = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color backgroundColor = isDark ? AppColors.background : AppColors.backgroundLight;
    
    final ThemeData pickerTheme = isDark 
        ? ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: Colors.grey[400]!,
              onPrimary: Colors.black, 
              surface: Colors.grey[900]!,
              onSurface: Colors.white, 
            ),
            dialogBackgroundColor: Colors.grey[900],
          )
        : ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primaryDark,
              onPrimary: Colors.white, 
              surface: AppColors.surfaceLight,
              onSurface: AppColors.textLightLight, 
            ),
            dialogBackgroundColor: AppColors.surfaceLight,
          );

    DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: agora,
      firstDate: agora,
      lastDate: agora.add(const Duration(days: 30)),
      helpText: "DATA DA RESERVA",
      builder: (context, child) {
        return Theme(
          data: pickerTheme,
          child: child!,
        );
      },
    );
    if (dataSelecionada == null || !context.mounted) return;

    TimeOfDay? horaEntrada = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: "HORÁRIO DE CHEGADA",
      builder: (context, child) {
        return Theme(
          data: pickerTheme,
          child: child!,
        );
      },
    );
    if (horaEntrada == null || !context.mounted) return;

    TimeOfDay? horaSaida = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: horaEntrada.hour + 1, minute: horaEntrada.minute),
      helpText: "HORÁRIO DE SAÍDA",
      builder: (context, child) {
        return Theme(
          data: pickerTheme,
          child: child!,
        );
      },
    );
    if (horaSaida == null || !context.mounted) return;

    final DateTime inicioDesejado = DateTime(
      dataSelecionada.year, dataSelecionada.month, dataSelecionada.day,
      horaEntrada.hour, horaEntrada.minute
    );
    final DateTime fimDesejado = DateTime(
      dataSelecionada.year, dataSelecionada.month, dataSelecionada.day,
      horaSaida.hour, horaSaida.minute
    );

    if (fimDesejado.isBefore(inicioDesejado)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("A saída deve ser depois da entrada!"), backgroundColor: Colors.redAccent));
      return;
    }

    try {
      QuerySnapshot reservasExistentes = await FirebaseFirestore.instance
          .collection('reservas')
          .where('estacionamentoId', isEqualTo: estacionamentoId)
          .where('vagaId', isEqualTo: vagaId)
          .where('status', isEqualTo: 'ativa')
          .get();

      bool temConflito = false;

      for (var doc in reservasExistentes.docs) {
        Map<String, dynamic> dados = doc.data() as Map<String, dynamic>;
        Timestamp? inicioExistenteTs = dados['timestampInicio'];
        Timestamp? fimExistenteTs = dados['timestampFim'];

        if (inicioExistenteTs != null && fimExistenteTs != null) {
          if (inicioDesejado.isBefore(fimExistenteTs.toDate()) && fimDesejado.isAfter(inicioExistenteTs.toDate())) {
            temConflito = true;
            break;
          }
        }
      }

      if (temConflito) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Horário indisponível!"), backgroundColor: Colors.orange));
        }
        return;
      }

      String dataTexto = "${dataSelecionada.day.toString().padLeft(2, '0')}/${dataSelecionada.month.toString().padLeft(2, '0')}";
      String horaTexto = "${horaEntrada.format(context)} - ${horaSaida.format(context)}";

      bool? confirmar = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: dialogBackground,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text("Reservar $nomeVaga?", style: TextStyle(color: dialogTitleColor, fontWeight: FontWeight.bold)),
          content: Text(
            "Agendamento para:\n📅 Dia: $dataTexto\n⏰ Horário: $horaTexto",
            style: TextStyle(color: dialogContentColor, fontSize: 16, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false), 
              child: const Text("Cancelar", style: TextStyle(color: Colors.redAccent))
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: backgroundColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () => Navigator.pop(context, true), 
              child: const Text("Confirmar ✅", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );

      if (confirmar != true) return;

      String userId = FirebaseAuth.instance.currentUser!.uid;
      bool ehParaAgora = inicioDesejado.difference(DateTime.now()).inMinutes.abs() < 15;

      if (ehParaAgora && statusAtual == 'livre') {
        await FirebaseFirestore.instance
            .collection('estacionamentos')
            .doc(estacionamentoId)
            .collection('vagas')
            .doc(vagaId)
            .update({
          'status': 'reservada',
          'reservadaPor': userId,
        });
      } else if (ehParaAgora && statusAtual != 'livre') {
         if (context.mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Atenção: A vaga está ocupada agora, mas sua reserva foi salva."), backgroundColor: Colors.orange));
         }
      }

      await FirebaseFirestore.instance.collection('reservas').add({
        'usuarioId': userId,
        'estacionamentoId': estacionamentoId,
        'vagaId': vagaId,
        'nomeEstacionamento': dadosEstacionamento['nome'],
        'nomeVaga': nomeVaga,
        'dataHoraInicio': FieldValue.serverTimestamp(),
        'status': 'ativa',
        'timestampInicio': Timestamp.fromDate(inicioDesejado),
        'timestampFim': Timestamp.fromDate(fimDesejado),
        'agendamentoData': "${dataSelecionada.day.toString().padLeft(2, '0')}/${dataSelecionada.month.toString().padLeft(2, '0')}/${dataSelecionada.year}",
        'agendamentoEntrada': "${horaEntrada.hour.toString().padLeft(2, '0')}:${horaEntrada.minute.toString().padLeft(2, '0')}",
        'agendamentoSaida': "${horaSaida.hour.toString().padLeft(2, '0')}:${horaSaida.minute.toString().padLeft(2, '0')}",
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: const Text("Agendamento realizado!", style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: primaryColor));
      }

    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erro: $e"), backgroundColor: Colors.redAccent));
      }
    }
  }

  @override
  Widget build(BuildContext context) { 
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    final Color background = isDark ? AppColors.background : AppColors.backgroundLight;
    final Color surface = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color textLight = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color textMuted = isDark ? AppColors.textMuted : AppColors.textMutedLight;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color primaryDarkest = isDark ? AppColors.primaryDarkest : AppColors.primaryDarker;
    final Color dividerColor = isDark ? AppColors.background : AppColors.backgroundLight;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(dadosEstacionamento['nome'] ?? 'Detalhes', style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: background, 
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.zero,
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 20),
            decoration: BoxDecoration(
              color: surface, 
              borderRadius: BorderRadius.circular(0),
              border: Border.all(color: surface, width: 1),
            ),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.location_on_rounded, color: primary, size: 20),
                    const SizedBox(width: 8),
                    Text("Endereço", style: TextStyle(fontWeight: FontWeight.bold, color: textLight.withValues(alpha: 0.9), fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(dadosEstacionamento['endereco'] ?? 'Sem endereço', style: TextStyle(color: textMuted, fontSize: 14, height: 1.4)),
                ),
                
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Divider(color: dividerColor, thickness: 2),
                ),

                Row(
                  children: [
                    const SizedBox(width: 16),
                    Icon(Icons.info_outline_rounded, color: primary, size: 20),
                    const SizedBox(width: 8),
                    Text("Regras", style: TextStyle(fontWeight: FontWeight.bold, color: textLight.withValues(alpha: 0.9), fontSize: 16)),
                  ],
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(dadosEstacionamento['regras'] ?? 'Sem regras cadastradas', style: TextStyle(color: textMuted, fontSize: 14, height: 1.4)),
                ),

                const SizedBox(height: 24),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () => _abrirMapa(context),
                    icon: const Icon(Icons.directions_rounded),
                    label: const Text("Traçar Rota até Aqui", style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryDarkest,
                      foregroundColor: textLight,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8.0),
            child: Text(
              "Selecione uma vaga para agendar:",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textLight.withValues(alpha: 0.9)),
            ),
          ),
          Expanded( //lista de vagas
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('estacionamentos')
                  .doc(estacionamentoId)
                  .collection('vagas')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text('Erro ao carregar.', style: TextStyle(color: Colors.redAccent.withValues(alpha: 0.8))));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: primary));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text('Nenhuma vaga cadastrada.', style: TextStyle(color: textMuted)));
                }

                var vagas = snapshot.data!.docs;

                return ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: vagas.length,
                  itemBuilder: (context, index) {
                    var vaga = vagas[index];
                    var dadosVaga = vaga.data() as Map<String, dynamic>;
                    String status = dadosVaga['status'] ?? 'desconhecido';
                    String nomeVaga = dadosVaga['identificador'] ?? 'Vaga ${index + 1}';
                    String tipo = dadosVaga['tipo'] ?? 'carro';

                    Color corStatus = textMuted;
                    IconData icone = tipo == 'moto' ? Icons.motorcycle_rounded : Icons.directions_car_rounded;
                    
                    if (status == 'livre') {
                      corStatus = primary;
                    } else if (status == 'ocupada') {
                      corStatus = Colors.redAccent;
                    } else if (status == 'reservada') {
                      corStatus = Colors.orangeAccent;
                    }

                    String? reservadaPor = dadosVaga['reservadaPor'];
                    String meuId = FirebaseAuth.instance.currentUser?.uid ?? '';
                    bool isMinhaReserva = (status == 'reservada' && reservadaPor == meuId);

                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(35),
                        border: Border.all(
                          color: isMinhaReserva ? primary.withValues(alpha: 0.5) : Colors.transparent, 
                          width: 1
                        )
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: corStatus.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icone, color: corStatus, size: 24),
                        ),
                        title: Text(nomeVaga, style: TextStyle(fontWeight: FontWeight.bold, color: textLight, fontSize: 16)),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            isMinhaReserva ? "RESERVADA POR VOCÊ" : "Status: ${status.toUpperCase()}",
                            style: TextStyle(color: corStatus.withValues(alpha: 0.8), fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ),
                        trailing: Icon(
                          status == 'livre' ? Icons.touch_app_rounded : Icons.edit_calendar_rounded,
                          color: textMuted.withValues(alpha: 0.5),
                        ),
                        onTap: () {
                          if (isMinhaReserva) {
                             ScaffoldMessenger.of(context).showSnackBar(
                               SnackBar(content: const Text("Você já tem essa vaga reservada agora!"), backgroundColor: isDark ? AppColors.primaryDark : AppColors.primaryDarker)
                             );
                          } else {
                            _confirmarReserva(context, vaga.id, nomeVaga, status, isDark);
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}