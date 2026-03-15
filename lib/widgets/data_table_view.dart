import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_theme.dart';

class DataTableView extends StatelessWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final int page;
  final int totalPages;
  final int total;
  final bool isLoading;
  final String? error;
  final VoidCallback onNext;
  final VoidCallback onPrev;
  final VoidCallback onRefresh;
  final ValueChanged<String>? onSearch;

  const DataTableView({
    super.key,
    required this.columns,
    required this.rows,
    required this.page,
    required this.totalPages,
    required this.total,
    required this.isLoading,
    this.error,
    required this.onNext,
    required this.onPrev,
    required this.onRefresh,
    this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Column(
      children: [
        // Search bar
        if (onSearch != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
                isMobile ? 12 : 20, isMobile ? 12 : 16,
                isMobile ? 12 : 20, 0),
            child: TextField(
              style: GoogleFonts.plusJakartaSans(
                  color: AppTheme.textPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Cari data...',
                prefixIcon: const Icon(Icons.search_rounded,
                    size: 20, color: AppTheme.textTertiary),
                filled: true,
                fillColor: AppTheme.surface2,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppTheme.surfaceBorder, width: 0.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide:
                      const BorderSide(color: AppTheme.surfaceBorder, width: 0.5),
                ),
              ),
              onSubmitted: onSearch,
            ),
          ),

        const SizedBox(height: 8),

        // Content
        Expanded(
          child: isLoading
              ? Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppTheme.primaryColor.withAlpha(180),
                    ),
                  ),
                )
              : error != null
                  ? _buildError(context)
                  : rows.isEmpty
                      ? _buildEmpty()
                      : isMobile
                          ? _buildMobileList(context)
                          : _buildDesktopTable(context),
        ),

        // Pagination
        Container(
          padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 12 : 20, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surface0,
            border: const Border(
                top: BorderSide(color: AppTheme.surfaceBorder, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$total data',
                  style: GoogleFonts.plusJakartaSans(
                    color: AppTheme.textTertiary,
                    fontSize: 12,
                  )),
              Row(
                children: [
                  _PagButton(
                    icon: Icons.chevron_left_rounded,
                    enabled: page > 1,
                    onTap: onPrev,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                            text: '$page',
                            style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700)),
                        TextSpan(
                            text: ' / $totalPages',
                            style:
                                const TextStyle(color: AppTheme.textTertiary)),
                      ]),
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  _PagButton(
                    icon: Icons.chevron_right_rounded,
                    enabled: page < totalPages,
                    onTap: onNext,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.dangerColor.withAlpha(15),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.warning_amber_rounded,
                  size: 32, color: AppTheme.dangerColor.withAlpha(180)),
            ),
            const SizedBox(height: 16),
            Text(error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                    color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.surface3,
                foregroundColor: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_rounded,
              size: 48, color: AppTheme.textTertiary.withAlpha(100)),
          const SizedBox(height: 12),
          Text('Tidak ada data',
              style: GoogleFonts.plusJakartaSans(
                  color: AppTheme.textTertiary, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SingleChildScrollView(
        child: Theme(
          data: Theme.of(context).copyWith(
            dataTableTheme: DataTableThemeData(
              headingRowColor: WidgetStateProperty.all(
                  AppTheme.surface2.withAlpha(150)),
              dataRowColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.hovered)) {
                  return AppTheme.surface3.withAlpha(80);
                }
                return Colors.transparent;
              }),
            ),
          ),
          child: DataTable(
            columns: columns,
            rows: rows,
            columnSpacing: 28,
            horizontalMargin: 20,
            dividerThickness: 0.3,
            dataRowMinHeight: 52,
            dataRowMaxHeight: 56,
          ),
        ),
      ),
    );
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      itemCount: rows.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        final row = rows[index];
        final cells = row.cells;
        return Container(
          decoration: AppDecorations.glassCard(),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _extractCellText(cells.first,
                        style: GoogleFonts.plusJakartaSans(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            fontSize: 14)),
                  ),
                  if (cells.length > 1) _extractCellWidget(cells.last),
                ],
              ),
              if (cells.length > 2) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 14,
                  runSpacing: 6,
                  children: [
                    for (int i = 1; i < cells.length - 1; i++)
                      _buildCellChip(columns[i], cells[i]),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCellChip(DataColumn col, DataCell cell) {
    final label = _extractColumnLabel(col);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ',
            style: GoogleFonts.plusJakartaSans(
                color: AppTheme.textTertiary,
                fontSize: 11,
                fontWeight: FontWeight.w500)),
        Flexible(
          child: _extractCellText(cell,
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 11, color: AppTheme.textSecondary)),
        ),
      ],
    );
  }

  String _extractColumnLabel(DataColumn col) {
    final widget = col.label;
    if (widget is Text) return widget.data ?? '';
    return '';
  }

  Widget _extractCellText(DataCell cell, {TextStyle? style}) {
    final child = cell.child;
    if (child is Text) {
      return Text(child.data ?? '',
          style: style ?? child.style, overflow: TextOverflow.ellipsis);
    }
    return child;
  }

  Widget _extractCellWidget(DataCell cell) => cell.child;
}

class _PagButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _PagButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: enabled
                  ? AppTheme.surfaceBorder
                  : AppTheme.surfaceBorder.withAlpha(60),
              width: 0.5,
            ),
          ),
          child: Icon(icon,
              size: 18,
              color: enabled
                  ? AppTheme.textSecondary
                  : AppTheme.textTertiary.withAlpha(80)),
        ),
      ),
    );
  }
}
