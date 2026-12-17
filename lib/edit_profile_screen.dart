import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';
import 'package:gestao_estacionamentos/widgets/monster_avatar.dart';
import 'package:gestao_estacionamentos/theme_provider.dart';

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic>? initialUserData;

  const EditProfileScreen({
    super.key,
    this.initialUserData,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;

  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  bool _isLoading = false;
  bool _isSaving = false;

  String? _initialEmail;
  String? _currentPhotoData;
  String? _newPhotoBase64;
  String? _newPhotoUrl;
  bool _photoRemoved = false;

  final ImagePicker _picker = ImagePicker();

  static const List<String> _presetAvatars = MonsterAvatar.presetMonsterIds;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    final data = widget.initialUserData ?? {};

    final initialName = data['nome'] ?? user?.displayName ?? '';
    final initialPhone = data['celular'] ?? data['telefone'] ?? '';
    _initialEmail = user?.email ?? data['email'] ?? '';

    _nameController = TextEditingController(text: initialName);
    _phoneController = TextEditingController(text: initialPhone);
    _emailController = TextEditingController(text: _initialEmail);

    _currentPhotoData = data['fotoPerfil'] ?? data['fotoUrl'] ?? user?.photoURL;

    if (widget.initialUserData == null && user != null) {
      _loadUserData(user.uid);
    }
  }

  Future<void> _loadUserData(String uid) async {
    setState(() => _isLoading = true);
    try {
      final doc = await FirebaseFirestore.instance.collection('usuarios').doc(uid).get();
      if (doc.exists && mounted) {
        final data = doc.data() ?? {};
        setState(() {
          if (_nameController.text.isEmpty && data['nome'] != null) {
            _nameController.text = data['nome'];
          }
          if (_phoneController.text.isEmpty && (data['celular'] != null || data['telefone'] != null)) {
            _phoneController.text = data['celular'] ?? data['telefone'] ?? '';
          }
          if (_emailController.text.isEmpty && data['email'] != null) {
            _emailController.text = data['email'];
            _initialEmail = data['email'];
          }
          _currentPhotoData = data['fotoPerfil'] ?? data['fotoUrl'] ?? _currentPhotoData;
        });
      }
    } catch (e) {
      debugPrint('Erro ao carregar dados do usuário: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = true}) {
    if (!mounted) return;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final Color backgroundColor = isDark ? AppColors.primaryDark : AppColors.primaryDarker;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.redAccent : backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // --- SELEÇÃO DE FOTO ---

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 75,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);

        setState(() {
          _newPhotoBase64 = base64String;
          _newPhotoUrl = null;
          _photoRemoved = false;
        });

        _showSnackBar('Foto selecionada com sucesso!', isError: false);
      }
    } catch (e) {
      _showSnackBar('Erro ao selecionar foto: $e');
    }
  }

  void _showPhotoOptions() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final Color surface = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color textLight = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color textMuted = isDark ? AppColors.textMuted : AppColors.textMutedLight;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color background = isDark ? AppColors.background : AppColors.backgroundLight;

    showModalBottomSheet(
      context: context,
      backgroundColor: surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (BuildContext context) {
        final hasAnyPhoto = _newPhotoBase64 != null || _newPhotoUrl != null || (!_photoRemoved && _currentPhotoData != null);

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: textMuted.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Foto de Perfil',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 20),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.photo_library_rounded, color: primary),
                  ),
                  title: Text('Escolher da Galeria', style: TextStyle(color: textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.camera_alt_rounded, color: primary),
                  ),
                  title: Text('Tirar Foto com a Câmera', style: TextStyle(color: textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.face_rounded, color: primary),
                  ),
                  title: Text('Escolher um Avatar Pronto', style: TextStyle(color: textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _showPresetAvatarsDialog();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.link_rounded, color: primary),
                  ),
                  title: Text('Inserir Link de Imagem (URL)', style: TextStyle(color: textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _showUrlInputDialog();
                  },
                ),
                if (hasAnyPhoto) ...[
                  Divider(color: background, height: 16),
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    ),
                    title: const Text('Remover Foto', style: TextStyle(color: Colors.redAccent)),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _newPhotoBase64 = null;
                        _newPhotoUrl = null;
                        _photoRemoved = true;
                      });
                      _showSnackBar('Foto removida', isError: false);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPresetAvatarsDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final Color surface = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color textLight = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color textMuted = isDark ? AppColors.textMuted : AppColors.textMutedLight;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              Icon(Icons.pets, color: primary),
              const SizedBox(width: 10),
              Text(
                'Escolha seu Monstrinho',
                style: TextStyle(color: textLight, fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: _presetAvatars.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 14,
                childAspectRatio: 0.78,
              ),
              itemBuilder: (context, index) {
                final monsterId = _presetAvatars[index];
                final isSelected = _newPhotoUrl == monsterId ||
                    (_newPhotoUrl == null && !_photoRemoved && _currentPhotoData == monsterId);
                final monsterName = MonsterAvatar.monsterNames[monsterId]?.split(' ').first ?? 'Monstro';

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _newPhotoUrl = monsterId;
                      _newPhotoBase64 = null;
                      _photoRemoved = false;
                    });
                    Navigator.pop(context);
                    _showSnackBar('Monstrinho $monsterName selecionado!', isError: false);
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? primary : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: primary.withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: ClipOval(
                          child: MonsterAvatar(
                            monsterId: monsterId,
                            size: 64,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        monsterName,
                        style: TextStyle(
                          color: isSelected ? primary : textLight,
                          fontSize: 12,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: TextStyle(color: textMuted)),
            ),
          ],
        );
      },
    );
  }

  void _showUrlInputDialog() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final Color surface = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color textLight = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color textMuted = isDark ? AppColors.textMuted : AppColors.textMutedLight;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color background = isDark ? AppColors.background : AppColors.backgroundLight;

    final urlController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Inserir Link de Imagem',
            style: TextStyle(color: textLight, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: urlController,
            style: TextStyle(color: textLight),
            decoration: InputDecoration(
              hintText: 'https://exemplo.com/foto.jpg',
              hintStyle: TextStyle(color: textMuted.withValues(alpha: 0.5)),
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: TextStyle(color: textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
              ),
              onPressed: () {
                final text = urlController.text.trim();
                if (text.isNotEmpty && (text.startsWith('http://') || text.startsWith('https://'))) {
                  setState(() {
                    _newPhotoUrl = text;
                    _newPhotoBase64 = null;
                    _photoRemoved = false;
                  });
                  Navigator.pop(context);
                  _showSnackBar('Foto definida com sucesso!', isError: false);
                } else {
                  _showSnackBar('Insira um link de imagem válido.');
                }
              },
              child: const Text('Confirmar'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAvatarImage() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;

    if (_newPhotoBase64 != null) {
      return Image.memory(
        base64Decode(_newPhotoBase64!),
        fit: BoxFit.cover,
        width: 110,
        height: 110,
      );
    }

    if (_newPhotoUrl != null) {
      if (MonsterAvatar.isMonster(_newPhotoUrl)) {
        return MonsterAvatar(
          monsterId: _newPhotoUrl!,
          size: 110,
        );
      }
      return Image.network(
        _newPhotoUrl!,
        fit: BoxFit.cover,
        width: 110,
        height: 110,
        errorBuilder: (_, __, ___) => Icon(Icons.pets, size: 60, color: primary),
      );
    }

    if (!_photoRemoved && _currentPhotoData != null && _currentPhotoData!.isNotEmpty) {
      final photo = _currentPhotoData!;
      if (MonsterAvatar.isMonster(photo)) {
        return MonsterAvatar(
          monsterId: photo,
          size: 110,
        );
      }
      if (photo.startsWith('http://') || photo.startsWith('https://')) {
        return Image.network(
          photo,
          fit: BoxFit.cover,
          width: 110,
          height: 110,
          errorBuilder: (_, __, ___) => Icon(Icons.pets, size: 60, color: primary),
        );
      } else if (photo.startsWith('data:image')) {
        try {
          final base64Pure = photo.split(',').last;
          return Image.memory(
            base64Decode(base64Pure),
            fit: BoxFit.cover,
            width: 110,
            height: 110,
          );
        } catch (_) {
          return Icon(Icons.pets, size: 60, color: primary);
        }
      } else {
        try {
          return Image.memory(
            base64Decode(photo),
            fit: BoxFit.cover,
            width: 110,
            height: 110,
          );
        } catch (_) {
          return Icon(Icons.pets, size: 60, color: primary);
        }
      }
    }

    return Icon(Icons.pets, size: 60, color: primary);
  }

  Future<bool> _promptReauthentication(User user) async {
    String enteredPassword = '';
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDark = themeProvider.isDarkMode;

    final Color surface = isDark ? AppColors.surface : AppColors.surfaceLight;
    final Color textLight = isDark ? AppColors.textLight : AppColors.textLightLight;
    final Color textMuted = isDark ? AppColors.textMuted : AppColors.textMutedLight;
    final Color primary = isDark ? AppColors.primary : AppColors.primaryDark;
    final Color background = isDark ? AppColors.background : AppColors.backgroundLight;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool obscureText = true;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Icon(Icons.security_rounded, color: primary),
                  const SizedBox(width: 10),
                  Text('Confirmar Senha', style: TextStyle(color: textLight, fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Por motivos de segurança, digite sua senha atual para aplicar essas alterações na conta:',
                    style: TextStyle(color: textMuted.withValues(alpha: 0.9), fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    obscureText: obscureText,
                    autofocus: true,
                    style: TextStyle(color: textLight),
                    decoration: InputDecoration(
                      hintText: 'Senha atual',
                      hintStyle: TextStyle(color: textMuted.withValues(alpha: 0.5)),
                      filled: true,
                      fillColor: background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureText ? Icons.visibility_off : Icons.visibility,
                          color: textMuted,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            obscureText = !obscureText;
                          });
                        },
                      ),
                    ),
                    onChanged: (val) => enteredPassword = val,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Cancelar', style: TextStyle(color: textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
                  ),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Confirmar'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true || enteredPassword.isEmpty) return false;

    try {
      final cred = EmailAuthProvider.credential(
        email: user.email ?? _initialEmail ?? '',
        password: enteredPassword,
      );
      await user.reauthenticateWithCredential(cred);
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        _showSnackBar('Senha atual incorreta.');
      } else {
        _showSnackBar('Erro de reautenticação: ${e.message ?? e.code}');
      }
      return false;
    } catch (e) {
      _showSnackBar('Erro de reautenticação: $e');
      return false;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final newName = _nameController.text.trim();
    final newEmail = _emailController.text.trim();
    final newPhone = _phoneController.text.trim();

    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmNewPasswordController.text.trim();

    if (newPassword.isNotEmpty) {
      if (newPassword.length < 6) {
        _showSnackBar('A nova senha deve ter no mínimo 6 caracteres.');
        return;
      }
      if (newPassword != confirmPassword) {
        _showSnackBar('As novas senhas não coincidem.');
        return;
      }
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showSnackBar('Usuário não autenticado.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final emailChanged = newEmail.toLowerCase() != (_initialEmail ?? '').toLowerCase();
      final passwordChanged = newPassword.isNotEmpty;

      if (emailChanged || passwordChanged) {
        final typedCurrentPass = _currentPasswordController.text.trim();
        if (typedCurrentPass.isNotEmpty) {
          try {
            final cred = EmailAuthProvider.credential(
              email: user.email ?? _initialEmail ?? '',
              password: typedCurrentPass,
            );
            await user.reauthenticateWithCredential(cred);
          } catch (e) {
            // Falha na senha pré-digitada, tentará via prompt caso receba requires-recent-login
          }
        }

        if (emailChanged) {
          try {
            await user.verifyBeforeUpdateEmail(newEmail);
            _showSnackBar(
              'Um link de confirmação foi enviado para o novo e-mail ($newEmail). Confirme para efetivar a alteração.',
              isError: false,
            );
          } on FirebaseAuthException catch (e) {
            if (e.code == 'requires-recent-login') {
              final ok = await _promptReauthentication(user);
              if (!ok) {
                setState(() => _isSaving = false);
                return;
              }
              await user.verifyBeforeUpdateEmail(newEmail);
              _showSnackBar(
                'Link de confirmação enviado para $newEmail. Confirme para concluir.',
                isError: false,
              );
            } else if (e.code == 'email-already-in-use') {
              _showSnackBar('Este e-mail já está em uso por outra conta.');
              setState(() => _isSaving = false);
              return;
            } else if (e.code == 'invalid-email') {
              _showSnackBar('Formato de e-mail inválido.');
              setState(() => _isSaving = false);
              return;
            } else {
              rethrow;
            }
          }
        }

        if (passwordChanged) {
          try {
            await user.updatePassword(newPassword);
            _showSnackBar('Senha alterada com sucesso!', isError: false);
          } on FirebaseAuthException catch (e) {
            if (e.code == 'requires-recent-login') {
              final ok = await _promptReauthentication(user);
              if (!ok) {
                setState(() => _isSaving = false);
                return;
              }
              await user.updatePassword(newPassword);
              _showSnackBar('Senha alterada com sucesso!', isError: false);
            } else if (e.code == 'weak-password') {
              _showSnackBar('A nova senha fornecida é muito fraca.');
              setState(() => _isSaving = false);
              return;
            } else {
              rethrow;
            }
          }
        }
      }

      await user.updateDisplayName(newName);

      String? photoUrlForAuth;
      if (_newPhotoUrl != null) {
        if (_newPhotoUrl!.startsWith('http://') || _newPhotoUrl!.startsWith('https://')) {
          photoUrlForAuth = _newPhotoUrl;
        } else {
          photoUrlForAuth = null;
        }
      } else if (_photoRemoved) {
        photoUrlForAuth = null;
      }

      if (photoUrlForAuth != null || _photoRemoved) {
        await user.updatePhotoURL(photoUrlForAuth);
      }

      final Map<String, dynamic> firestoreUpdates = {
        'nome': newName,
        'email': newEmail,
        'celular': newPhone,
        'telefone': newPhone,
        'dataAtualizacao': FieldValue.serverTimestamp(),
      };

      if (_photoRemoved) {
        firestoreUpdates['fotoPerfil'] = FieldValue.delete();
      } else if (_newPhotoBase64 != null) {
        firestoreUpdates['fotoPerfil'] = 'data:image/jpeg;base64,$_newPhotoBase64';
      } else if (_newPhotoUrl != null) {
        firestoreUpdates['fotoPerfil'] = _newPhotoUrl;
      }

      await FirebaseFirestore.instance.collection('usuarios').doc(user.uid).update(firestoreUpdates);

      _showSnackBar('Dados da conta atualizados com sucesso!', isError: false);

      if (mounted) {
        Navigator.pop(context, true);
      }
    } on FirebaseAuthException catch (e) {
      _showSnackBar('Erro de autenticação: ${e.message ?? e.code}');
    } catch (e) {
      _showSnackBar('Erro ao salvar dados: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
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

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Editar Conta', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: surface,
        foregroundColor: textLight,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: primary))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // --- ÁREA DE FOTO DE PERFIL ---
                    Center(
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          GestureDetector(
                            onTap: _showPhotoOptions,
                            child: Container(
                              width: 120,
                              height: 120,
                              decoration: BoxDecoration(
                                color: surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: primary, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: primary.withValues(alpha: 0.2),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: _buildAvatarImage(),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: _showPhotoOptions,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: primary,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 20,
                                color: isDark ? AppColors.background : AppColors.backgroundLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: TextButton.icon(
                        onPressed: _showPhotoOptions,
                        icon: Icon(Icons.edit_rounded, size: 16, color: primary),
                        label: Text(
                          'Alterar Foto de Perfil',
                          style: TextStyle(
                            color: primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- SEÇÃO DE DADOS BÁSICOS ---
                    Text(
                      'DADOS PESSOAIS',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),

                    _buildFormField(
                      label: 'Nome Completo',
                      controller: _nameController,
                      icon: Icons.person_outline_rounded,
                      textCapitalization: TextCapitalization.words,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Informe seu nome completo';
                        }
                        return null;
                      },
                      isDark: isDark,
                      textLight: textLight,
                      textMuted: textMuted,
                      surface: surface,
                      primary: primary,
                    ),
                    const SizedBox(height: 16),

                    _buildFormField(
                      label: 'Telefone / Celular',
                      controller: _phoneController,
                      icon: Icons.phone_android_rounded,
                      keyboardType: TextInputType.phone,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Informe seu telefone ou celular';
                        }
                        return null;
                      },
                      isDark: isDark,
                      textLight: textLight,
                      textMuted: textMuted,
                      surface: surface,
                      primary: primary,
                    ),
                    const SizedBox(height: 16),

                    _buildFormField(
                      label: 'E-mail',
                      controller: _emailController,
                      icon: Icons.alternate_email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      helperText: 'Alterações no e-mail podem exigir confirmação por link.',
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Informe seu e-mail';
                        }
                        if (!val.contains('@') || !val.contains('.')) {
                          return 'Informe um e-mail válido';
                        }
                        return null;
                      },
                      isDark: isDark,
                      textLight: textLight,
                      textMuted: textMuted,
                      surface: surface,
                      primary: primary,
                    ),
                    const SizedBox(height: 32),

                    // --- SEÇÃO DE ALTERAÇÃO DE SENHA ---
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: primary.withValues(alpha: 0.15),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  Icons.lock_reset_rounded,
                                  color: primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Alterar Senha',
                                      style: TextStyle(
                                        color: textLight,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'Preencha apenas se desejar mudar a senha',
                                      style: TextStyle(
                                        color: textMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),

                          _buildPasswordField(
                            label: 'Senha Atual (opcional para agilizar validação)',
                            controller: _currentPasswordController,
                            obscureText: _obscureCurrentPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureCurrentPassword = !_obscureCurrentPassword;
                              });
                            },
                            isDark: isDark,
                            textLight: textLight,
                            textMuted: textMuted,
                            background: background,
                            primary: primary,
                          ),
                          const SizedBox(height: 16),

                          _buildPasswordField(
                            label: 'Nova Senha',
                            controller: _newPasswordController,
                            obscureText: _obscureNewPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                            },
                            isDark: isDark,
                            textLight: textLight,
                            textMuted: textMuted,
                            background: background,
                            primary: primary,
                          ),
                          const SizedBox(height: 16),

                          _buildPasswordField(
                            label: 'Confirmar Nova Senha',
                            controller: _confirmNewPasswordController,
                            obscureText: _obscureConfirmPassword,
                            onToggleVisibility: () {
                              setState(() {
                                _obscureConfirmPassword = !_obscureConfirmPassword;
                              });
                            },
                            isDark: isDark,
                            textLight: textLight,
                            textMuted: textMuted,
                            background: background,
                            primary: primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- BOTÃO SALVAR ALTERAÇÕES ---
                    SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primary,
                          foregroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
                          disabledBackgroundColor: surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: isDark ? AppColors.background : AppColors.backgroundLight,
                                  strokeWidth: 3,
                                ),
                              )
                            : const Text(
                                'SALVAR ALTERAÇÕES',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.2,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFormField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? helperText,
    String? Function(String?)? validator,
    required bool isDark,
    required Color textLight,
    required Color textMuted,
    required Color surface,
    required Color primary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textMuted.withValues(alpha: 0.8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: surface, width: 2),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            validator: validator,
            style: TextStyle(color: textLight, fontSize: 16),
            cursorColor: primary,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: textMuted),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              helperText,
              style: TextStyle(
                color: textMuted.withValues(alpha: 0.6),
                fontSize: 11,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required bool isDark,
    required Color textLight,
    required Color textMuted,
    required Color background,
    required Color primary,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: textMuted.withValues(alpha: 0.8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            style: TextStyle(color: textLight, fontSize: 16),
            cursorColor: primary,
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.lock_outline_rounded, color: textMuted),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: textMuted,
                ),
                onPressed: onToggleVisibility,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }
}