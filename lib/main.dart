import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/app_theme.dart';
import 'models/karyawan_model.dart';
import 'models/gaji_model.dart';
import 'models/jabatan_model.dart';
import 'models/golongan_model.dart';
import 'models/pendapatan_model.dart';
import 'models/potongan_model.dart';
import 'models/profil_model.dart';
import 'models/user_model.dart';
import 'providers/auth_provider.dart';
import 'providers/data_provider.dart';
import 'services/crud_service.dart';

import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/karyawan/karyawan_screen.dart';
import 'screens/gaji/gaji_screen.dart';
import 'screens/pendapatan/pendapatan_screen.dart';
import 'screens/potongan/potongan_screen.dart';
import 'screens/jabatan/jabatan_screen.dart';
import 'screens/golongan/golongan_screen.dart';
import 'screens/profil/profil_screen.dart';
import 'screens/user/user_screen.dart';
import 'screens/laporan/laporan_screen.dart';
import 'screens/penggajian/penggajian_input_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PayrollApp());
}

class PayrollApp extends StatelessWidget {
  const PayrollApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => DataProvider<KaryawanModel>(
            CrudService(endpoint: '/karyawan', fromJson: KaryawanModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<GajiModel>(
            CrudService(endpoint: '/gaji', fromJson: GajiModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<JabatanModel>(
            CrudService(endpoint: '/jabatan', fromJson: JabatanModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<GolonganModel>(
            CrudService(endpoint: '/golongan', fromJson: GolonganModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<PendapatanModel>(
            CrudService(
                endpoint: '/pendapatan', fromJson: PendapatanModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<PotonganModel>(
            CrudService(
                endpoint: '/potongan', fromJson: PotonganModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<ProfilModel>(
            CrudService(endpoint: '/profil', fromJson: ProfilModel.fromJson),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DataProvider<UserModel>(
            CrudService(endpoint: '/user', fromJson: UserModel.fromJson),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Payroll Management',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        themeMode: ThemeMode.dark,
        home: const SplashScreen(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/dashboard': (_) => const DashboardScreen(),
          '/karyawan': (_) => const KaryawanScreen(),
          '/gaji': (_) => const GajiScreen(),
          '/pendapatan': (_) => const PendapatanScreen(),
          '/potongan': (_) => const PotonganScreen(),
          '/jabatan': (_) => const JabatanScreen(),
          '/golongan': (_) => const GolonganScreen(),
          '/profil': (_) => const ProfilScreen(),
          '/users': (_) => const UserScreen(),
          '/laporan': (_) => const LaporanScreen(),
          '/penggajian-input': (_) => const PenggajianInputScreen(),
          '/profile': (_) => const ProfileScreen(),
        },
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final auth = context.read<AuthProvider>();
    await auth.checkAuth();
    if (!mounted) return;

    if (auth.isAuthenticated) {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface0,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryColor.withAlpha(20),
                border: Border.all(color: AppTheme.primaryColor.withAlpha(60)),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryColor.withAlpha(30),
                    blurRadius: 40,
                    spreadRadius: -4,
                  ),
                ],
              ),
              child: const Icon(Icons.account_balance_wallet,
                  size: 48, color: AppTheme.primaryColor),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppTheme.primaryColor.withAlpha(180),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
