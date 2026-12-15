import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart'; 
import 'package:gestao_estacionamentos/constants/map_styles.dart';
import 'package:gestao_estacionamentos/constants/firebase_collection_paths.dart';
import 'package:gestao_estacionamentos/models/estacionamento.dart';
import 'package:gestao_estacionamentos/login_screen.dart';
import 'package:gestao_estacionamentos/my_reservations_screen.dart';
import 'package:gestao_estacionamentos/edit_profile_screen.dart';
import 'package:gestao_estacionamentos/admin_dashboard_screen.dart';
import 'package:gestao_estacionamentos/widgets/monster_avatar.dart';
import 'package:gestao_estacionamentos/theme_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    MapTab(),
    ProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Mapa'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: isDark ? AppColors.primary : AppColors.primaryLight,
        unselectedItemColor: isDark ? AppColors.textMuted.withOpacity(0.5) : AppColors.textMutedLight,
        onTap: _onItemTapped,
      ),
      appBar: AppBar(
        title: const Text('Gestão de Estacionamentos', style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight,
        foregroundColor: isDark ? AppColors.textLight : AppColors.textLightLight,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.nightlight_rounded),
            tooltip: isDark ? 'Modo Claro' : 'Modo Escuro',
            onPressed: themeProvider.toggleTheme,
          ),
        ],
      ),
      body: _widgetOptions.elementAt(_selectedIndex),
    );
  }
}

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  State<MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<MapTab> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  
  BitmapDescriptor? _customPin; 

  // Removed _estacionamentoSelecionado and _idEstacionamentoSelecionado - using model approach

  static const CameraPosition _posicaoInicial = CameraPosition(
    target: LatLng(-10.916377, -37.670540), 
    zoom: 15.0,
  );

  @override
  void initState() {
    super.initState();
    _carregarPinPersonalizado(); 
  }

  Future<void> _carregarPinPersonalizado() async {
    final BitmapDescriptor icon = await BitmapDescriptor.fromAssetImage(
      const ImageConfiguration(size: Size(48, 48)), 
      'lib/assets/pin_parking.png', 
    );
   
    if (mounted) {
      setState(() {
        _customPin = icon;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Localizar Vagas', style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: isDark ? AppColors.surface : AppColors.surfaceLight, 
        foregroundColor: isDark ? AppColors.textLight : AppColors.textLightLight,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection(FirebaseCollectionPaths.estacionamentos).snapshots(),
        builder: (context, snapshot) {
          Set<Marker> markers = {};

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              final estacao = Estacionamento.fromFirestore(doc);
              if (estacao.localizacao != null) {
                markers.add(
                  Marker(
                    markerId: MarkerId(estacao.id),
                    position: LatLng(
                      estacao.localizacao!.latitude, 
                      estacao.localizacao!.longitude,
                    ),
                    icon: _customPin ?? BitmapDescriptor.defaultMarker,

                    onTap: () async {
                      final GoogleMapController controller = await _controller.future;
                      controller.animateCamera(
                        CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: LatLng(
                              estacao.localizacao!.latitude - 0.002, 
                              estacao.localizacao!.longitude,
                            ),
                            zoom: 16.0,
                          ),
                        ),
                      );
                    },
                  ),
                );
              }
            }
          }

          return GoogleMap(
            initialCameraPosition: _posicaoInicial,
            onMapCreated: (controller) {
              controller.setMapStyle(MapStyles.darkTheme); 
              if (!_controller.isCompleted) {
                _controller.complete(controller);
              }
            },
            markers: markers,

            zoomControlsEnabled: false,      
            mapToolbarEnabled: false,        
            compassEnabled: false,           
            myLocationButtonEnabled: false,  
            myLocationEnabled: true,         
            
            tiltGesturesEnabled: false, 
            rotateGesturesEnabled: false,    

            minMaxZoomPreference: const MinMaxZoomPreference(4.5, 20.0),
            cameraTargetBounds: CameraTargetBounds(
              LatLngBounds(
                southwest: const LatLng(-85.0, -179.9),
                northeast: const LatLng(85.0, 179.9),
              ),
            ),
            onTap: (_) {
              // Clear selection when tapping elsewhere
              setState(() {
                // _idEstacionamentoSelecionado = null;  // Removed - using different approach
              });
            },
          );
        },
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  Future<void> _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _garantirPerfil(String uid, String email) async {
    final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'nome': 'Usuário',
        'email': email,
        'tipoPerfil': 'usuario',
      });
    }
  }

  Future<void> _carregarPerfil(String uid, String email, BuildContext context) async {
    final docRef = FirebaseFirestore.instance.collection('usuarios').doc(uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await _garantirPerfil(uid, email);
    }
  }

  Widget _buildAvatarWidget(String? fotoPerfil) {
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
            errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 60, color: AppColors.primary),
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
          return const Icon(Icons.pets, size: 60, color: AppColors.primary);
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
          return const Icon(Icons.pets, size: 60, color: AppColors.primary);
        }
      }
    }

    return const Icon(Icons.pets, size: 60, color: AppColors.primary);
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.background,
            ),
            onPressed: () => _signOut(context), 
            child: const Text("Sessão expirada. Sair."),
          ),
        ),
      );
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('usuarios').doc(user.uid).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }

        Map<String, dynamic> dados = {};
        String nomeUsuario = user.displayName ?? 'Usuário';
        String tipoPerfil = 'usuario';
        String emailUsuario = user.email ?? '';
        String telefoneUsuario = '';
        String? fotoPerfil = user.photoURL;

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
        } else {
          _carregarPerfil(user.uid, emailUsuario, context);
        }

        void openEditProfile() {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => EditProfileScreen(initialUserData: dados),
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Meu Perfil', style: TextStyle(fontWeight: FontWeight.bold)), 
            automaticallyImplyLeading: false,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textLight,
            elevation: 0,
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_rounded, color: AppColors.primary),
                tooltip: 'Editar Conta',
                onPressed: openEditProfile,
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: GestureDetector(
                    onTap: openEditProfile,
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          width: 106,
                          height: 106,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.primary, width: 2.5),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.15),
                                blurRadius: 20,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: _buildAvatarWidget(fotoPerfil),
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
                            color: AppColors.background,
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
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nome', style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12)),
                      const SizedBox(height: 4),
                      Text(nomeUsuario, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.textLight)),
                      const Divider(color: AppColors.background, height: 24, thickness: 2),
                      
                      Text('E-mail', style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12)),
      const SizedBox(height: 4),
      Text(emailUsuario, style: const TextStyle(fontSize: 16, color: AppColors.textLight)),

      if (telefoneUsuario.isNotEmpty) ...[
        const Divider(color: AppColors.background, height: 24, thickness: 2),
        Text('Telefone / Celular', style: TextStyle(color: AppColors.textMuted.withValues(alpha: 0.7), fontSize: 12)),
        const SizedBox(height: 4),
        Text(telefoneUsuario, style: const TextStyle(fontSize: 16, color: AppColors.textLight)),
      ],
    ],
  ),
),
                Padding(
                  padding: const EdgeInsets.only(top: 14.0),
                  child: Chip(
                    label: Text(
                      tipoPerfil.toUpperCase(), 
                      style: TextStyle(
                        color: tipoPerfil == 'admin' ? AppColors.textLight : AppColors.background,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    backgroundColor: tipoPerfil == 'admin' ? AppColors.primaryDarkest : AppColors.primary,
                    side: BorderSide.none,
                  ),
                ),
                
                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton.icon(
                    onPressed: openEditProfile,
                    icon: const Icon(Icons.manage_accounts_rounded, color: AppColors.primary),
                    label: const Text('Editar Dados da Conta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primary, width: 2),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const MyReservationsScreen())),
                    icon: const Icon(Icons.list_alt_rounded),
                    label: const Text('Minhas Reservas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary, 
                      foregroundColor: AppColors.background,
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
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminDashboardScreen())),
                      icon: const Icon(Icons.admin_panel_settings_rounded),
                      label: const Text('Painel do Administrador', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryDarkest, 
                        foregroundColor: AppColors.textLight,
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
          ),
        );
      },
    );
  }
}