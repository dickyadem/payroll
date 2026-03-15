import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/data_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

class UserScreen extends StatefulWidget {
  const UserScreen({super.key});

  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<UserModel>>().loadData();
    });
  }

  void _showSnack(String msg, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? AppTheme.dangerColor : AppTheme.successColor,
    ));
  }

  Future<void> _showRegisterForm() async {
    final firstCtrl = TextEditingController();
    final lastCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();
    final deptCtrl = TextEditingController();
    String role = 'USER';

    await showFormDialog(
      context: context,
      title: 'Register User Baru',
      fields: [
        TextFormField(
            controller: firstCtrl,
            decoration: const InputDecoration(labelText: 'Nama Depan')),
        const FormFieldGap(),
        TextFormField(
            controller: lastCtrl,
            decoration: const InputDecoration(labelText: 'Nama Belakang')),
        const FormFieldGap(),
        TextFormField(
            controller: emailCtrl,
            decoration: const InputDecoration(labelText: 'Email')),
        const FormFieldGap(),
        TextFormField(
            controller: passCtrl,
            decoration: const InputDecoration(labelText: 'Password'),
            obscureText: true),
        const FormFieldGap(),
        StatefulBuilder(builder: (ctx, setSt) {
          return DropdownButtonFormField<String>(
            value: role,
            decoration: const InputDecoration(labelText: 'Role'),
            items: ['ADMIN', 'MANAGER', 'HR', 'FINANCE', 'USER']
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: (v) => setSt(() => role = v ?? 'USER'),
          );
        }),
        const FormFieldGap(),
        TextFormField(
            controller: deptCtrl,
            decoration: const InputDecoration(labelText: 'Department')),
      ],
      onSubmit: () async {
        final auth = context.read<AuthProvider>();
        return auth.registerUser(
          firstName: firstCtrl.text,
          lastName: lastCtrl.text,
          email: emailCtrl.text,
          password: passCtrl.text,
          role: role,
          department: deptCtrl.text,
        );
      },
      submitText: 'Register',
    );

    if (mounted) {
      context.read<DataProvider<UserModel>>().loadData();
    }
  }

  Future<void> _showResetPasswordForm(String email) async {
    final passCtrl = TextEditingController();

    await showFormDialog(
      context: context,
      title: 'Reset Password - $email',
      fields: [
        TextFormField(
          controller: passCtrl,
          decoration: const InputDecoration(labelText: 'Password Baru'),
          obscureText: true,
        ),
      ],
      onSubmit: () async {
        final auth = context.read<AuthProvider>();
        final error = await auth.resetPassword(email, passCtrl.text);
        if (error == null) _showSnack('Password berhasil direset');
        return error;
      },
      submitText: 'Reset',
    );
  }

  Future<void> _showChangePasswordForm() async {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();

    await showFormDialog(
      context: context,
      title: 'Ubah Password',
      fields: [
        TextFormField(
          controller: oldCtrl,
          decoration: const InputDecoration(labelText: 'Password Lama'),
          obscureText: true,
        ),
        const FormFieldGap(),
        TextFormField(
          controller: newCtrl,
          decoration: const InputDecoration(labelText: 'Password Baru'),
          obscureText: true,
        ),
      ],
      onSubmit: () async {
        final auth = context.read<AuthProvider>();
        final error = await auth.changePassword(oldCtrl.text, newCtrl.text);
        if (error == null) _showSnack('Password berhasil diubah');
        return error;
      },
      submitText: 'Ubah',
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<UserModel>>();
    final auth = context.watch<AuthProvider>();

    return AppScaffold(
      title: 'Manajemen User',
      actions: [
        IconButton(
          icon: const Icon(Icons.lock_reset),
          tooltip: 'Ubah Password Saya',
          onPressed: _showChangePasswordForm,
        ),
      ],
      floatingActionButton: auth.user?.isAdmin == true
          ? FloatingActionButton(
              onPressed: _showRegisterForm,
              child: const Icon(Icons.person_add),
            )
          : null,
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Username')),
          DataColumn(label: Text('Role')),
          DataColumn(label: Text('Department')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((u) => DataRow(cells: [
                  DataCell(Text(u.email)),
                  DataCell(Text(u.username)),
                  DataCell(Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: u.isAdmin
                          ? AppTheme.dangerColor.withAlpha(25)
                          : AppTheme.primaryColor.withAlpha(25),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(u.role,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: u.isAdmin
                              ? AppTheme.dangerColor
                              : AppTheme.primaryColor,
                        )),
                  )),
                  DataCell(Text(u.department)),
                  DataCell(auth.user?.isAdmin == true
                      ? IconButton(
                          icon: const Icon(Icons.lock_reset,
                              color: AppTheme.warningColor, size: 20),
                          tooltip: 'Reset Password',
                          onPressed: () => _showResetPasswordForm(u.email),
                        )
                      : const SizedBox()),
                ]))
            .toList(),
        page: prov.page,
        totalPages: prov.totalPages,
        total: prov.total,
        isLoading: prov.isLoading,
        error: prov.error,
        onNext: prov.nextPage,
        onPrev: prov.prevPage,
        onRefresh: () => prov.loadData(),
        onSearch: (s) => prov.search(s),
      ),
    );
  }
}
