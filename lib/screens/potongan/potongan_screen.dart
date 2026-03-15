import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/potongan_model.dart';
import '../../models/jabatan_model.dart';
import '../../providers/data_provider.dart';
import '../../services/crud_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

final _currencyFmt =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

class PotonganScreen extends StatefulWidget {
  const PotonganScreen({super.key});

  @override
  State<PotonganScreen> createState() => _PotonganScreenState();
}

class _PotonganScreenState extends State<PotonganScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<PotonganModel>>().loadData();
    });
  }

  Future<void> _showForm({PotonganModel? item}) async {
    final idCtrl = TextEditingController(text: item?.idPotongan ?? '');
    final namaCtrl = TextEditingController(text: item?.namaPotongan ?? '');
    final nominalCtrl =
        TextEditingController(text: item != null ? '${item.nominal.toInt()}' : '');
    final ketCtrl = TextEditingController(text: item?.keterangan ?? '');
    String jabatan = item?.idJabatan ?? '';

    List<JabatanModel> jabatanList = [];
    try {
      jabatanList = await CrudService<JabatanModel>(
              endpoint: '/jabatan', fromJson: JabatanModel.fromJson)
          .listAll();
    } catch (_) {}

    if (!mounted) return;
    final isEdit = item != null;

    await showFormDialog(
      context: context,
      title: isEdit ? 'Edit Potongan' : 'Tambah Potongan',
      fields: [
        TextFormField(
          controller: idCtrl,
          decoration: const InputDecoration(labelText: 'ID Potongan'),
          enabled: !isEdit,
        ),
        const FormFieldGap(),
        TextFormField(
          controller: namaCtrl,
          decoration: const InputDecoration(labelText: 'Nama Potongan'),
        ),
        const FormFieldGap(),
        TextFormField(
          controller: nominalCtrl,
          decoration: const InputDecoration(labelText: 'Nominal'),
          keyboardType: TextInputType.number,
        ),
        const FormFieldGap(),
        StatefulBuilder(builder: (ctx, setSt) {
          return DropdownButtonFormField<String>(
            value: jabatan.isEmpty ? null : jabatan,
            decoration: const InputDecoration(labelText: 'Jabatan'),
            items: jabatanList
                .map((j) => DropdownMenuItem(
                    value: j.idJabatan, child: Text(j.namaJabatan)))
                .toList(),
            onChanged: (v) => setSt(() => jabatan = v ?? ''),
          );
        }),
        const FormFieldGap(),
        TextFormField(
          controller: ketCtrl,
          decoration: const InputDecoration(labelText: 'Keterangan'),
          maxLines: 2,
        ),
      ],
      onSubmit: () async {
        final prov = context.read<DataProvider<PotonganModel>>();
        final data = {
          'ID_Potongan': idCtrl.text,
          'Nama_Potongan': namaCtrl.text,
          'Nominal': double.tryParse(nominalCtrl.text) ?? 0,
          'ID_Jabatan': jabatan,
          'Keterangan': ketCtrl.text,
        };
        return isEdit ? prov.update(item.idPotongan, data) : prov.create(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<PotonganModel>>();

    return AppScaffold(
      title: 'Potongan',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Nominal')),
          DataColumn(label: Text('Jabatan')),
          DataColumn(label: Text('Keterangan')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((p) => DataRow(cells: [
                  DataCell(Text(p.idPotongan)),
                  DataCell(Text(p.namaPotongan)),
                  DataCell(Text(_currencyFmt.format(p.nominal))),
                  DataCell(Text(p.namaJabatan ?? p.idJabatan)),
                  DataCell(Text(p.keterangan)),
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
                            title: 'Hapus Potongan',
                            message: 'Hapus ${p.namaPotongan}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(p.idPotongan);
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
