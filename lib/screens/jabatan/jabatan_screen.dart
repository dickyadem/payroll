import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/jabatan_model.dart';
import '../../providers/data_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

class JabatanScreen extends StatefulWidget {
  const JabatanScreen({super.key});

  @override
  State<JabatanScreen> createState() => _JabatanScreenState();
}

class _JabatanScreenState extends State<JabatanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<JabatanModel>>().loadData();
    });
  }

  Future<void> _showForm({JabatanModel? item}) async {
    final idCtrl = TextEditingController(text: item?.idJabatan ?? '');
    final namaCtrl = TextEditingController(text: item?.namaJabatan ?? '');
    final isEdit = item != null;

    await showFormDialog(
      context: context,
      title: isEdit ? 'Edit Jabatan' : 'Tambah Jabatan',
      fields: [
        TextFormField(
          controller: idCtrl,
          decoration: const InputDecoration(labelText: 'ID Jabatan'),
          enabled: !isEdit,
        ),
        const FormFieldGap(),
        TextFormField(
          controller: namaCtrl,
          decoration: const InputDecoration(labelText: 'Nama Jabatan'),
        ),
      ],
      onSubmit: () async {
        final prov = context.read<DataProvider<JabatanModel>>();
        final data = {'ID_Jabatan': idCtrl.text, 'Nama_Jabatan': namaCtrl.text};
        return isEdit ? prov.update(item.idJabatan, data) : prov.create(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<JabatanModel>>();

    return AppScaffold(
      title: 'Jabatan',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID Jabatan')),
          DataColumn(label: Text('Nama Jabatan')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((j) => DataRow(cells: [
                  DataCell(Text(j.idJabatan)),
                  DataCell(Text(j.namaJabatan)),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: AppTheme.warningColor, size: 20),
                        onPressed: () => _showForm(item: j),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: AppTheme.dangerColor, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: 'Hapus Jabatan',
                            message: 'Hapus ${j.namaJabatan}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(j.idJabatan);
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
