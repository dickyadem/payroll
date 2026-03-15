import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/golongan_model.dart';
import '../../providers/data_provider.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

class GolonganScreen extends StatefulWidget {
  const GolonganScreen({super.key});

  @override
  State<GolonganScreen> createState() => _GolonganScreenState();
}

class _GolonganScreenState extends State<GolonganScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<GolonganModel>>().loadData();
    });
  }

  Future<void> _showForm({GolonganModel? item}) async {
    final idCtrl = TextEditingController(text: item?.idGolongan ?? '');
    final namaCtrl = TextEditingController(text: item?.namaGolongan ?? '');
    final isEdit = item != null;

    await showFormDialog(
      context: context,
      title: isEdit ? 'Edit Golongan' : 'Tambah Golongan',
      fields: [
        TextFormField(
          controller: idCtrl,
          decoration: const InputDecoration(labelText: 'ID Golongan'),
          enabled: !isEdit,
        ),
        const FormFieldGap(),
        TextFormField(
          controller: namaCtrl,
          decoration: const InputDecoration(labelText: 'Nama Golongan'),
        ),
      ],
      onSubmit: () async {
        final prov = context.read<DataProvider<GolonganModel>>();
        final data = {'ID_Golongan': idCtrl.text, 'Nama_Golongan': namaCtrl.text};
        return isEdit ? prov.update(item.idGolongan, data) : prov.create(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<GolonganModel>>();

    return AppScaffold(
      title: 'Golongan',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID Golongan')),
          DataColumn(label: Text('Nama Golongan')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((g) => DataRow(cells: [
                  DataCell(Text(g.idGolongan)),
                  DataCell(Text(g.namaGolongan)),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: AppTheme.warningColor, size: 20),
                        onPressed: () => _showForm(item: g),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: AppTheme.dangerColor, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: 'Hapus Golongan',
                            message: 'Hapus ${g.namaGolongan}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(g.idGolongan);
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
