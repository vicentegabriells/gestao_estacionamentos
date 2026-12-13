import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gestao_estacionamentos/constants/app_colors.dart'; 
import 'package:gestao_estacionamentos/constants/map_styles.dart';
import 'package:gestao_estacionamentos/login_screen.dart';
import 'package:gestao_estacionamentos/parking_details_screen.dart';
import 'package:gestao_estacionamentos/my_reservations_screen.dart';
import 'package:gestao_estacionamentos/admin_dashboard_screen.dart';
import 'package:gestao_estacionamentos/edit_profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static final List<Widget> _widgetOptions = <Widget>[
    const MapTab(),
    const ProfileTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.surface,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Mapa'),
          BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: 'Perfil'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textMuted.withOpacity(0.5),
        onTap: _onItemTapped,
      ),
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

  Map<String, dynamic>? _estacionamentoSelecionado;
  String? _idEstacionamentoSelecionado;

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Localizar Vagas', style: TextStyle(fontWeight: FontWeight.bold)), 
        backgroundColor: AppColors.surface, 
        foregroundColor: AppColors.textLight,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('estacionamentos').snapshots(),
        builder: (context, snapshot) {
          Set<Marker> markers = {};

          if (snapshot.hasData) {
            for (var doc in snapshot.data!.docs) {
              var dados = doc.data() as Map<String, dynamic>;
              if (dados.containsKey('localizacao')) {
                GeoPoint p = dados['localizacao'];
                markers.add(
                  Marker(
                    markerId: MarkerId(doc.id),
                    position: LatLng(p.latitude, p.longitude),
                    icon: _customPin ?? BitmapDescriptor.defaultMarker,

                    onTap: () async {
                      final GoogleMapController controller = await _controller.future;
                      controller.animateCamera(
                        CameraUpdate.newCameraPosition(
                          CameraPosition(
                            target: LatLng(p.latitude - 0.002, p.longitude),
                            zoom: 16.0,
                          ),
                        ),
                      );

                      setState(() {
                        _idEstacionamentoSelecionado = doc.id;
                        _estacionamentoSelecionado = dados;
                      });
                    },
                  ),
                );
              }
            }
          }

          return Stack(
            children: [
              GoogleMap(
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
                  if (_idEstacionamentoSelecionado != null) {
                    setState(() {
                      _idEstacionamentoSelecionado = null;
                      _estacionamentoSelecionado = null;
                    });
                  }
                },
              ),

              if (_idEstacionamentoSelecionado != null && _estacionamentoSelecionado != null)
                Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Material(
                    color: Colors.transparent,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.local_parking_rounded, color: AppColors.primary, size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _estacionamentoSelecionado?['nome']?.toString() ?? 'Estacionamento',
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textLight,
                                        height: 1.2,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Toque para ver vagas e detalhes',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted.withOpacity(0.8),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close_rounded, color: AppColors.textMuted),
                                onPressed: () {
                                  setState(() {
                                    _idEstacionamentoSelecionado = null;
                                    _estacionamentoSelecionado = null;
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () {
                                final id = _idEstacionamentoSelecionado!;
                                final dados = _estacionamentoSelecionado!;
                                
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => ParkingDetailsScreen(
                                      estacionamentoId: id,
                                      dadosEstacionamento: dados,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.background,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'VER DETALHES',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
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

  Widget _buildAvatarWidget(String? fotoPerfil) {
    if (fotoPerfil != null && fotoPerfil.isNotEmpty) {
      if (fotoPerfil.startsWith('http://') || fotoPerfil.startsWith('https://')) {
        return ClipOval(
          child: Image.network(
            fotoPerfil,
            width: 100,
            height: 100,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.person_rounded, size: 60, color: AppColors.primary),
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
          return const Icon(Icons.person_rounded, size: 60, color: AppColors.primary);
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
          return const Icon(Icons.person_rounded, size: 60, color: AppColors.primary);
        }
      }
    }

    return const Icon(Icons.person_rounded, size: 60, color: AppColors.primary);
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
          _garantirPerfil(user.uid, emailUsuario);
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