import 'package:flutter/material.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLightTheme = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isLightTheme ? AppColors.backgroundLight : AppColors.background,
      appBar: AppBar(
        title: const Text('Meu Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
        automaticallyImplyLeading: false,
        backgroundColor: _isLightTheme ? AppColors.surfaceLight : AppColors.surface,
        foregroundColor: _isLightTheme ? AppColors.textLightLight : AppColors.textLight,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
            tooltip: 'Editar Conta',
            onPressed: () {
              // Navigate to edit profile or show edit bottom sheet
            },
          ),
          IconButton(
            icon: Icon(
              _isLightTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: AppColors.primary,
            ),
            tooltip: _isLightTheme ? 'Tema escuro' : 'Tema claro',
            onPressed: () {
              setState(() {
                _isLightTheme = !_isLightTheme;
              });
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 24),
            Center(
              child: GestureDetector(
                onTap: () {
                  // Open profile edit
                },
                child: Container(
                  width: 106,
                  height: 106,
                  decoration: BoxDecoration(
                    color: _isLightTheme ? AppColors.surfaceLight : AppColors.surface,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.person_rounded,
                      size: 50,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildProfileDetail(
              icon: Icons.person_outlined,
              title: 'Nome',
              value: 'Usuário',
              isLight: _isLightTheme,
            ),
            _buildProfileDetail(
              icon: Icons.email_outlined,
              title: 'E-mail',
              value: 'usuario@exemplo.com',
              isLight: _isLightTheme,
            ),
            _buildProfileDetail(
              icon: Icons.phone_outlined,
              title: 'Telefone / Celular',
              value: '(11) 98888-8888',
              isLight: _isLightTheme,
            ),

            const Divider(color: AppColors.background, height: 24, thickness: 2),

            _buildProfileDetail(
              icon: Icons.shopping_cart_outlined,
              title: 'Minhas Reservas',
              value: '3 reservas ativas',
              isLight: _isLightTheme,
              onTap: () {
                // Navigate to reservations
              },
            ),

            const SizedBox(height: 24),

            _buildActionButton(
              icon: Icons.logout_rounded,
              label: 'Sair do Aplicativo',
              color: Colors.redAccent,
              onPressed: () {
                // Show logout confirmation
              },
              isLight: _isLightTheme,
            ),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileDetail({
    required IconData icon,
    required String title,
    required String value,
    required bool isLight,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: isLight ? AppColors.textMutedLight : AppColors.textMuted, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: isLight ? AppColors.textMutedLight : AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.textLight,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            InkWell(
              onTap: onTap,
              child: Icon(
                Icons.arrow_forward_ios,
                size: 14,
                color: isLight ? AppColors.textMutedLight : AppColors.textMuted,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
    required bool isLight,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: SizedBox(
        width: double.infinity,
        height: 54,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, color: color),
          label: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: isLight ? color : Color(0xFFc1f0dd), width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
    );
  }
}