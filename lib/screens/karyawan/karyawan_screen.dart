import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/karyawan_model.dart';
import '../../models/jabatan_model.dart';
import '../../models/golongan_model.dart';
import '../../providers/data_provider.dart';
import '../../services/crud_service.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/data_table_view.dart';
import '../../widgets/form_dialog.dart';

class KaryawanScreen extends StatefulWidget {
  const KaryawanScreen({super.key});

  @override
  State<KaryawanScreen> createState() => _KaryawanScreenState();
}

class _KaryawanScreenState extends State<KaryawanScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider<KaryawanModel>>().loadData();
    });
  }

  Future<void> _showForm({KaryawanModel? item}) async {
    final idCtrl = TextEditingController(text: item?.idKaryawan ?? '');
    final namaCtrl = TextEditingController(text: item?.namaKaryawan ?? '');
    final emailCtrl = TextEditingController(text: item?.email ?? '');
    final divisiCtrl = TextEditingController(text: item?.divisi ?? '');
    final statusCtrl = TextEditingController(text: item?.statusPernikahan ?? 'Belum Menikah');
    final anakCtrl = TextEditingController(text: '${item?.jumlahAnak ?? 0}');
    String golongan = item?.idGolongan ?? '';
    String jabatan = item?.idJabatan ?? '';

    // Load jabatan & golongan lists
    final jabatanService = CrudService<JabatanModel>(
        endpoint: '/jabatan', fromJson: JabatanModel.fromJson);
    final golonganService = CrudService<GolonganModel>(
        endpoint: '/golongan', fromJson: GolonganModel.fromJson);

    List<JabatanModel> jabatanList = [];
    List<GolonganModel> golonganList = [];
    try {
      jabatanList = await jabatanService.listAll();
      golonganList = await golonganService.listAll();
    } catch (_) {}

    if (!mounted) return;

    final isEdit = item != null;

    await showFormDialog(
      context: context,
      title: isEdit ? 'Edit Karyawan' : 'Tambah Karyawan',
      fields: [
        TextFormField(
          controller: idCtrl,
          decoration: const InputDecoration(labelText: 'ID Karyawan'),
          enabled: !isEdit,
        ),
        const FormFieldGap(),
        TextFormField(
          controller: namaCtrl,
          decoration: const InputDecoration(labelText: 'Nama Karyawan'),
        ),
        const FormFieldGap(),
        TextFormField(
          controller: emailCtrl,
          decoration: const InputDecoration(labelText: 'Email'),
        ),
        const FormFieldGap(),
        StatefulBuilder(builder: (ctx, setSt) {
          return DropdownButtonFormField<String>(
            value: golongan.isEmpty ? null : golongan,
            decoration: const InputDecoration(labelText: 'Golongan'),
            items: golonganList
                .map((g) => DropdownMenuItem(
                    value: g.idGolongan, child: Text(g.namaGolongan)))
                .toList(),
            onChanged: (v) => setSt(() => golongan = v ?? ''),
          );
        }),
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
          controller: divisiCtrl,
          decoration: const InputDecoration(labelText: 'Divisi'),
        ),
        const FormFieldGap(),
        DropdownButtonFormField<String>(
          value: statusCtrl.text,
          decoration: const InputDecoration(labelText: 'Status Pernikahan'),
          items: ['Belum Menikah', 'Menikah', 'Cerai']
              .map((s) => DropdownMenuItem(value: s, child: Text(s)))
              .toList(),
          onChanged: (v) => statusCtrl.text = v ?? '',
        ),
        const FormFieldGap(),
        TextFormField(
          controller: anakCtrl,
          decoration: const InputDecoration(labelText: 'Jumlah Anak'),
          keyboardType: TextInputType.number,
        ),
      ],
      onSubmit: () async {
        final prov = context.read<DataProvider<KaryawanModel>>();
        final data = {
          'ID_Karyawan': idCtrl.text,
          'Nama_Karyawan': namaCtrl.text,
          'email': emailCtrl.text,
          'ID_Golongan': golongan,
          'ID_Jabatan': jabatan,
          'Divisi': divisiCtrl.text,
          'Status_Pernikahan': statusCtrl.text,
          'Jumlah_Anak': int.tryParse(anakCtrl.text) ?? 0,
        };
        return isEdit ? prov.update(item.idKaryawan, data) : prov.create(data);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<DataProvider<KaryawanModel>>();

    return AppScaffold(
      title: 'Karyawan',
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showForm(),
        child: const Icon(Icons.add),
      ),
      body: DataTableView(
        columns: const [
          DataColumn(label: Text('ID')),
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Email')),
          DataColumn(label: Text('Jabatan')),
          DataColumn(label: Text('Golongan')),
          DataColumn(label: Text('Divisi')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: prov.items
            .map((k) => DataRow(cells: [
                  DataCell(Text(k.idKaryawan)),
                  DataCell(Text(k.namaKaryawan)),
                  DataCell(Text(k.email)),
                  DataCell(Text(k.namaJabatan ?? k.idJabatan)),
                  DataCell(Text(k.namaGolongan ?? k.idGolongan)),
                  DataCell(Text(k.divisi)),
                  DataCell(Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit,
                            color: AppTheme.warningColor, size: 20),
                        onPressed: () => _showForm(item: k),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete,
                            color: AppTheme.dangerColor, size: 20),
                        onPressed: () async {
                          final ok = await showConfirmDialog(
                            context: context,
                            title: 'Hapus Karyawan',
                            message: 'Hapus ${k.namaKaryawan}?',
                          );
                          if (ok == true && mounted) {
                            prov.deleteItem(k.idKaryawan);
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
