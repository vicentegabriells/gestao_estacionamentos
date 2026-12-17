import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';
import 'package:gestao_estacionamentos/theme_provider.dart';
import 'package:gestao_estacionamentos/edit_profile_screen.dart';
import 'package:gestao_estacionamentos/my_reservations_screen.dart';
import 'package:gestao_estacionamentos/admin_dashboard_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gestao_estacionamentos/widgets/monster_avatar.dart';
import 'package:gestao_estacionamentos/login_screen.dart';
import 'dart:convert';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _buildAvatarWidget(String? fotoPerfil, Color surfaceColor, Color primaryColor) {
    if (fotoPerfil != null && fotoPerfil.isNotEmpty) {
      if (MonsterAvatar.isMonster(fotoPerfil)) {
        return ClipOval(
          child: MonsterAvatar(
            monsterId: fotoPerfil,
            size: 100,
          ),
        );
      } else if (fotoPerfil.startsWith('http://') || fotoPerfil.startsWith('https://')) {
        return ClipOval(
          child: Image.network(
            fotoPerfil,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Icon(Icons.pets, size: 60, color: primaryColor),
          ),
        );
      } else if (fotoPerfil.startsWith('data:image')) {
        try {
          final base64Pure = fotoPerfil.split(',').last;
          return ClipOval(
            child: Image.memory(
              base64Decode(base64Pure),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          );
        } catch (_) {
          return Icon(Icons.pets, size: 60, color: primaryColor);
        }
      } else {
        try {
          return ClipOval(
            child: Image.memory(
              base64Decode(fotoPerfil),
              width: 100,
              height: 100,
              fit: BoxFit.cover,
            ),
          );
        } catch (_) {
          return Icon(Icons.pets, size: 60, color: primaryColor);
        }
      }
    }

    return Icon(Icons.pets, size: 60, color: primaryColor);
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

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Meu Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        backgroundColor: surface,
        foregroundColor: textLight,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.edit_rounded, color: primary),
            tooltip: 'Editar Conta',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const EditProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('usuarios')
            .doc(FirebaseAuth.instance.currentUser?.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primary),
            );
          }

          Map<String, dynamic> dados = {};
          String nomeUsuario = FirebaseAuth.instance.currentUser?.displayName ?? 'Usuário';
          String tipoPerfil = 'usuario';
          String emailUsuario = FirebaseAuth.instance.currentUser?.email ?? '';
          String telefoneUsuario = '';
          String? fotoPerfil = FirebaseAuth.instance.currentUser?.photoURL;

          if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
            try {
              dados = snapshot.data!.data() as Map<String, dynamic>;
              nomeUsuario = dados['nome'] ?? nomeUsuario;
              tipoPerfil = dados['tipoPerfil'] ?? tipoPerfil;
              telefoneUsuario = dados['celular'] ?? dados['telefone'] ?? '';
              fotoPerfil = dados['fotoPerfil'] ?? dados['fotoUrl'] ?? fotoPerfil;
            } catch (e) {
              debugPrint("Erro ao ler dados: $e");
            }
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    ),
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 106,
                          height: 106,
                          decoration: BoxDecoration(
                            color: surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: primary, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: primary.withValues(alpha: 0.15),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: _buildAvatarWidget(fotoPerfil, surface, primary),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.edit_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nome', style: TextStyle(color: textMuted.withValues(alpha: 0.7), fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(nomeUsuario, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textLight)),
                      Divider(color: background, height: 24, thickness: 2),

                      Text('E-mail', style: TextStyle(color: textMuted.withValues(alpha: 0.7), fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(emailUsuario, style: TextStyle(fontSize: 16, color: textLight)),

                      if (telefoneUsuario.isNotEmpty) ...[
                        Divider(color: background, height: 24, thickness: 2),
                        Text('Telefone / Celular', style: TextStyle(color: textMuted.withValues(alpha: 0.7), fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(telefoneUsuario, style: TextStyle(fontSize: 16, color: textLight)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                Padding(
                  padding: const EdgeInsets.only(top: 14.0),
                  child: Chip(
                    label: Text(
                      tipoPerfil.toUpperCase(),
                      style: TextStyle(
                        color: tipoPerfil == 'admin' ? textLight : background,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: tipoPerfil == 'admin' ? primaryDarkest : primary,
                    side: BorderSide.none,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                    ),
                    icon: Icon(Icons.manage_accounts_rounded, color: primary),
                    label: Text('Editar Dados da Conta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primary)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: primary, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => const MyReservationsScreen()),
                    ),
                    icon: const Icon(Icons.list_alt_rounded),
                    label: const Text('Minhas Reservas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: background,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                  ),
                ),

                if (tipoPerfil == 'admin') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
                      ),
                      icon: const Icon(Icons.admin_panel_settings_rounded),
                      label: const Text('Painel do Administrador', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryDarkest,
                        foregroundColor: textLight,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: () => _signOut(context),
                    icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
                    label: const Text('Sair do Aplicativo', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.redAccent)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}