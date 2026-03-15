import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AppScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppTheme.surface0,
        body: Row(
          children: [
            SizedBox(width: 250, child: _SidebarNav(currentTitle: title)),
            Container(width: 0.5, color: AppTheme.surfaceBorder),
            Expanded(
              child: Scaffold(
                backgroundColor: AppTheme.surface1,
                appBar: AppBar(
                  title: Text(title),
                  automaticallyImplyLeading: false,
                  actions: actions,
                ),
                body: body,
                floatingActionButton: floatingActionButton,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.surface1,
      appBar: AppBar(title: Text(title), actions: actions),
      drawer: const _MobileDrawer(),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }
}

// ── Desktop Sidebar ──
class _SidebarNav extends StatelessWidget {
  final String currentTitle;
  const _SidebarNav({required this.currentTitle});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Container(
      color: AppTheme.surface0,
      child: Column(
        children: [
          // Logo header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, Color(0xFF0369A1)],
                    ),
                  ),
                  child: const Icon(Icons.account_balance_wallet_rounded,
                      size: 18, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Text('Payroll',
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.5,
                    )),
              ],
            ),
          ),
          // User info
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.surface2.withAlpha(120),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppTheme.surfaceBorder.withAlpha(80)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppTheme.primaryColor.withAlpha(30),
                    child: Text(
                      (user?.username ?? 'U')[0].toUpperCase(),
                      style: GoogleFonts.spaceGrotesk(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.username ?? '',
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis),
                        Text(user?.role ?? '',
                            style: TextStyle(
                                color: AppTheme.primaryColor.withAlpha(200),
                                fontSize: 10,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const _SectionLabel('MENU'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _NavItem(Icons.grid_view_rounded, 'Dashboard', '/dashboard'),
                _NavItem(Icons.people_alt_rounded, 'Karyawan', '/karyawan'),
                _NavItem(Icons.payments_rounded, 'Gaji', '/gaji'),
                _NavItem(Icons.add_card_rounded, 'Input Gaji', '/penggajian-input'),
                _NavItem(Icons.trending_up_rounded, 'Pendapatan', '/pendapatan'),
                _NavItem(Icons.trending_down_rounded, 'Potongan', '/potongan'),
                const SizedBox(height: 8),
                const _SectionLabel('MASTER DATA'),
                _NavItem(Icons.badge_rounded, 'Jabatan', '/jabatan'),
                _NavItem(Icons.military_tech_rounded, 'Golongan', '/golongan'),
                _NavItem(Icons.apartment_rounded, 'Profil', '/profil'),
                const SizedBox(height: 8),
                const _SectionLabel('LAPORAN'),
                _NavItem(Icons.assessment_rounded, 'Laporan', '/laporan'),
                if (user?.isAdmin == true)
                  _NavItem(Icons.admin_panel_settings_rounded, 'Users', '/users'),
                const SizedBox(height: 8),
                const _SectionLabel('AKUN'),
                _NavItem(Icons.person_rounded, 'Profil Saya', '/profile'),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(12),
            child: _NavItem(
              Icons.logout_rounded,
              'Logout',
              '',
              isLogout: true,
              onTap: () async {
                await auth.logout();
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (_) => false,
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 20, 6),
      child: Text(label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: AppTheme.textTertiary,
            letterSpacing: 1.2,
          )),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String route;
  final bool isLogout;
  final VoidCallback? onTap;

  const _NavItem(this.icon, this.title, this.route,
      {this.isLogout = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final currentRoute = ModalRoute.of(context)?.settings.name;
    final isSelected = !isLogout && currentRoute == route;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          leading: Icon(icon,
              size: 19,
              color: isLogout
                  ? AppTheme.dangerColor.withAlpha(180)
                  : isSelected
                      ? AppTheme.primaryColor
                      : AppTheme.textTertiary),
          title: Text(title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isLogout
                    ? AppTheme.dangerColor.withAlpha(180)
                    : isSelected
                        ? AppTheme.textPrimary
                        : AppTheme.textSecondary,
              )),
          dense: true,
          visualDensity: const VisualDensity(vertical: -2),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          tileColor: isSelected
              ? AppTheme.primaryColor.withAlpha(20)
              : Colors.transparent,
          onTap: onTap ??
              () {
                if (currentRoute != route) {
                  Navigator.pushReplacementNamed(context, route);
                }
              },
        ),
      ),
    );
  }
}

// ── Mobile Drawer ──
class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Drawer(
      backgroundColor: AppTheme.surface0,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
            decoration: BoxDecoration(
              color: AppTheme.surface2.withAlpha(120),
              border: const Border(
                  bottom: BorderSide(color: AppTheme.surfaceBorder, width: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: AppTheme.primaryColor.withAlpha(30),
                  child: Text(
                    (user?.username ?? 'U')[0].toUpperCase(),
                    style: GoogleFonts.spaceGrotesk(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.username ?? '',
                    style: GoogleFonts.spaceGrotesk(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                Text('${user?.email ?? ''} / ${user?.role ?? ''}',
                    style: const TextStyle(
                        color: AppTheme.textTertiary, fontSize: 12)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              children: [
                _drawerItem(context, Icons.grid_view_rounded, 'Dashboard', '/dashboard'),
                _drawerItem(context, Icons.people_alt_rounded, 'Karyawan', '/karyawan'),
                _drawerItem(context, Icons.payments_rounded, 'Gaji', '/gaji'),
                _drawerItem(context, Icons.add_card_rounded, 'Input Gaji', '/penggajian-input'),
                _drawerItem(context, Icons.trending_up_rounded, 'Pendapatan', '/pendapatan'),
                _drawerItem(context, Icons.trending_down_rounded, 'Potongan', '/potongan'),
                const Divider(height: 16),
                _drawerItem(context, Icons.badge_rounded, 'Jabatan', '/jabatan'),
                _drawerItem(context, Icons.military_tech_rounded, 'Golongan', '/golongan'),
                _drawerItem(context, Icons.apartment_rounded, 'Profil', '/profil'),
                const Divider(height: 16),
                _drawerItem(context, Icons.assessment_rounded, 'Laporan', '/laporan'),
                if (user?.isAdmin == true)
                  _drawerItem(context, Icons.admin_panel_settings_rounded, 'Users', '/users'),
                const Divider(height: 16),
                _drawerItem(context, Icons.person_rounded, 'Profil Saya', '/profile'),
              ],
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.logout_rounded,
                color: AppTheme.dangerColor.withAlpha(180), size: 20),
            title: Text('Logout',
                style: TextStyle(
                    color: AppTheme.dangerColor.withAlpha(180), fontSize: 13)),
            onTap: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              }
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _drawerItem(
      BuildContext context, IconData icon, String title, String route) {
    final current = ModalRoute.of(context)?.settings.name;
    final selected = current == route;
    return ListTile(
      leading: Icon(icon,
          size: 20,
          color: selected ? AppTheme.primaryColor : AppTheme.textTertiary),
      title: Text(title,
          style: TextStyle(
            fontSize: 13,
            color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          )),
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      tileColor:
          selected ? AppTheme.primaryColor.withAlpha(20) : Colors.transparent,
      onTap: () {
        Navigator.pop(context);
        if (current != route) Navigator.pushReplacementNamed(context, route);
      },
    );
  }
}
