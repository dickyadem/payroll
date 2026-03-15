import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/profil_model.dart';
import '../../providers/data_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<ProfilModel>>().loadData();
    });
  }

  Future<void> _showForm({ProfilModel? item}) async {
    final idCtrl = TextEditingController(text: item?.idProfil ?? '');
    final namaCtrl = TextEditingController(text: item?.nama ?? '');
    final alamatCtrl = TextEditingController(text: item?.alamat ?? '');
    final telpCtrl = TextEditingController(text: item?.telepon ?? '');
    final faxCtrl = TextEditingController(text: item?.fax ?? '');
    final emailCtrl = TextEditingController(text: item?.email ?? '');
    final webCtrl = TextEditingController(text: item?.website ?? '');
    final isEdit = item != null;

    await showFormDialog(
      context: context,
      title: isEdit ? 'Edit Profil' : 'Tambah Profil',
      fields: [
        TextFormField(
            controller: idCtrl,
            decoration: const InputDecoration(labelText: 'ID Profil'),
            enabled: !isEdit),
        const FormFieldGap(),
        TextFormField(
            controller: namaCtrl,
            decoration: const InputDecoration(labelText: 'Nama Perusahaan')),
        const FormFieldGap(),
        TextFormField(
            controller: alamatCtrl,
            decoration: const InputDecoration(labelText: 'Alamat'),
            maxLines: 2),
        const FormFieldGap(),
        TextFormField(
            controller: telpCtrl,
            decoration: const InputDecoration(labelText: 'Telepon')),
        const FormFieldGap(),
        TextFormField(
            controller: faxCtrl,
            decoration: const InputDecoration(labelText: 'Fax')),
        const FormFieldGap(),
        TextFormField(
            controller: emailCtrl,
            decoration: const InputDecoration(labelText: 'Email')),
        const FormFieldGap(),
        TextFormField(
            controller: webCtrl,
            decoration: const InputDecoration(labelText: 'Website')),
      ],
      onSubmit: () async {
        final prov = context.read<DataProvider<ProfilModel>>();
        final data = {
          'ID_Profil': idCtrl.text,
          'Nama': namaCtrl.text,
          'Alamat': alamatCtrl.text,
          'Telepon': telpCtrl.text,
          'Fax': faxCtrl.text,
          'Email': emailCtrl.text,
          'Website': webCtrl.text,
        };
        return isEdit ? prov.update(item.idProfil, data) : prov.create(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<ProfilModel>>();

    return AppScaffold(
      title: 'Profil Perusahaan',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Alamat')),
          DataColumn(label: Text('Telepon')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((p) => DataRow(cells: [
                  DataCell(Text(p.idProfil)),
                  DataCell(Text(p.nama)),
                  DataCell(Text(p.alamat)),
                  DataCell(Text(p.telepon)),
                  DataCell(Text(p.email)),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: AppTheme.warningColor, size: 20),
                        onPressed: () => _showForm(item: p),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: AppTheme.dangerColor, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: 'Hapus Profil',
                            message: 'Hapus ${p.nama}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(p.idProfil);
                          }
                        },
                      ),
                    ],
                  )),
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
