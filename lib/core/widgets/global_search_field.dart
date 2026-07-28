import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/budgets/screens/budget_detail_screen.dart';
import '../../features/dashboard/providers/global_search_provider.dart';
import '../../features/employees/screens/employee_form_screen.dart';
import '../../features/expenses/screens/expense_detail_screen.dart';

class GlobalSearchField extends ConsumerStatefulWidget {
  const GlobalSearchField({super.key});

  @override
  ConsumerState<GlobalSearchField> createState() => _GlobalSearchFieldState();
}

class _GlobalSearchFieldState extends ConsumerState<GlobalSearchField> {
  final _layerLink = LayerLink();
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _debounce;
  OverlayEntry? _overlayEntry;

  @override
  void dispose() {
    _debounce?.cancel();
    _removeOverlay();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(searchQueryProvider.notifier).state = value;
      if (value.trim().length >= 2) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _select(SearchResult r) {
    _removeOverlay();
    _controller.clear();
    _focusNode.unfocus();
    switch (r.type) {
      case SearchResultType.employee:
        showEmployeeFormModal(context, employeeId: r.id);
      case SearchResultType.budget:
        showBudgetDetailDrawer(context, r.id);
      case SearchResultType.expense:
        showExpenseDetailDrawer(context, r.id);
    }
  }

  void _showOverlay() {
    _removeOverlay();
    _overlayEntry = OverlayEntry(
      builder: (context) => Stack(
        children: [
          Positioned.fill(
              child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: _removeOverlay)),
          Positioned(
            width: 320,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: const Offset(0, 44),
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(14),
                child: Consumer(
                  builder: (context, ref, _) {
                    final resultsAsync = ref.watch(globalSearchResultsProvider);
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 320),
                      child: resultsAsync.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(
                              child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2))),
                        ),
                        error: (e, st) => const SizedBox.shrink(),
                        data: (results) {
                          if (results.isEmpty) {
                            return const Padding(
                                padding: EdgeInsets.all(16),
                                child: Text('Aucun résultat',
                                    style: TextStyle(fontSize: 13)));
                          }
                          return ListView(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            children: [
                              for (final r in results)
                                ListTile(
                                  dense: true,
                                  title: Text(r.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13.5)),
                                  subtitle: Text(
                                      '${r.category} · ${r.subtitle}',
                                      style: const TextStyle(fontSize: 11.5)),
                                  onTap: () => _select(r),
                                ),
                            ],
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        onChanged: _onChanged,
        decoration: const InputDecoration(
          hintText: 'Rechercher partout...',
          prefixIcon: Icon(Icons.search_rounded, size: 20),
          isDense: true,
          contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 14),
        ),
      ),
    );
  }
}
