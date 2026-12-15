import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart';
import 'package:gestao_estacionamentos/widgets/monster_avatar.dart';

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

  // Lista dos 6 avatares de monstrinhos estilizados na paleta de cores AppColors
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: isError ? Colors.redAccent : AppColors.primaryDark,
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
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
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
                      color: AppColors.textMuted.withValues(alpha: 0.3),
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
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
                  ),
                  title: const Text('Escolher da Galeria', style: TextStyle(color: AppColors.textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                  ),
                  title: const Text('Tirar Foto com a Câmera', style: TextStyle(color: AppColors.textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.face_rounded, color: AppColors.primary),
                  ),
                  title: const Text('Escolher um Avatar Pronto', style: TextStyle(color: AppColors.textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _showPresetAvatarsDialog();
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.link_rounded, color: AppColors.primary),
                  ),
                  title: const Text('Inserir Link de Imagem (URL)', style: TextStyle(color: AppColors.textLight)),
                  onTap: () {
                    Navigator.pop(context);
                    _showUrlInputDialog();
                  },
                ),
                if (hasAnyPhoto) ...[
                  const Divider(color: AppColors.background, height: 16),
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
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.pets, color: AppColors.primary),
              SizedBox(width: 10),
              Text(
                'Escolha seu Monstrinho',
                style: TextStyle(color: AppColors.textLight, fontWeight: FontWeight.bold, fontSize: 18),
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
                            color: isSelected ? AppColors.primary : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.4),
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
                          color: isSelected ? AppColors.primary : AppColors.textLight,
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
              child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted)),
            ),
          ],
        );
      },
    );
  }

  void _showUrlInputDialog() {
    final urlController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text(
            'Inserir Link de Imagem',
            style: TextStyle(color: AppColors.textLight, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: urlController,
            style: const TextStyle(color: AppColors.textLight),
            decoration: InputDecoration(
              hintText: 'https://exemplo.com/foto.jpg',
              hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.background,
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

  // Helper para renderizar a imagem do avatar com base no estado atual
  Widget _buildAvatarImage() {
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
        errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 60, color: AppColors.primary),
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
          errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 60, color: AppColors.primary),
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
          return const Icon(Icons.pets, size: 60, color: AppColors.primary);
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
          return const Icon(Icons.pets, size: 60, color: AppColors.primary);
        }
      }
    }

    return const Icon(Icons.pets, size: 60, color: AppColors.primary);
  }

  // --- REAUTENTICAÇÃO ---

  Future<bool> _promptReauthentication(User user) async {
    String enteredPassword = '';
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        bool obscureText = true;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: const Row(
                children: [
                  Icon(Icons.security_rounded, color: AppColors.primary),
                  SizedBox(width: 10),
                  Text('Confirmar Senha', style: TextStyle(color: AppColors.textLight, fontSize: 18)),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Por motivos de segurança, digite sua senha atual para aplicar essas alterações na conta:',
                    style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.9), fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    obscureText: obscureText,
                    autofocus: true,
                    style: const TextStyle(color: AppColors.textLight),
                    decoration: InputDecoration(
                      hintText: 'Senha atual',
                      hintStyle: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.5)),
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          obscureText ? Icons.visibility_off : Icons.visibility,
                          color: AppColors.textMuted,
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
                  child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.background,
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

  // --- SALVAMENTO DOS DADOS ---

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

      // 1. Atualizar E-mail ou Senha no FirebaseAuth se solicitado
      if (emailChanged || passwordChanged) {
        // Se o usuário digitou senha atual no formulário, podemos tentar reautenticar logo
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

        // Alterar E-mail
        if (emailChanged) {
          try {
            // Tenta atualizar e-mail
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

        // Alterar Senha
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

      // 2. Atualizar DisplayName e PhotoURL no FirebaseAuth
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

      // 3. Atualizar documento no Firestore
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Editar Conta', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.textLight,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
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
                                color: AppColors.surface,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.primary, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.2),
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
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt_rounded,
                                size: 20,
                                color: AppColors.background,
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
                        icon: const Icon(Icons.edit_rounded, size: 16, color: AppColors.primary),
                        label: const Text(
                          'Alterar Foto de Perfil',
                          style: TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // --- SEÇÃO DE DADOS BÁSICOS ---
                    const Text(
                      'DADOS PESSOAIS',
                      style: TextStyle(
                        color: AppColors.primary,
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
                    ),
                    const SizedBox(height: 32),

                    // --- SEÇÃO DE ALTERAÇÃO DE SENHA ---
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.15),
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
                                  color: AppColors.primary.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.lock_reset_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Alterar Senha',
                                      style: TextStyle(
                                        color: AppColors.textLight,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'Preencha apenas se desejar mudar a senha',
                                      style: TextStyle(
                                        color: AppColors.textMuted,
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
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.background,
                          disabledBackgroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: AppColors.background,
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted.withValues(alpha: 0.8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surface, width: 2),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            textCapitalization: textCapitalization,
            validator: validator,
            style: const TextStyle(color: AppColors.textLight, fontSize: 16),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.textMuted),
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
                color: AppColors.textMuted.withValues(alpha: 0.6),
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
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.textMuted.withValues(alpha: 0.8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            style: const TextStyle(color: AppColors.textLight, fontSize: 16),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.textMuted),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                  color: AppColors.textMuted,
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
