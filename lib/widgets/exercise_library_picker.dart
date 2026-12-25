import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/app_colors.dart';
import 'exercise_tile.dart';
import 'section_header.dart';

/// The grid of predefined exercises used to pick a workout's exercise.
///
/// Exercises are split into pages so the tiles (and their illustrations) stay
/// large and easy to see. A pager with dots and arrows lets the user move
/// between pages when the category has more exercises than fit on one page.
class ExerciseLibraryPicker extends StatefulWidget {
  final List<Exercise> exercises;
  final String? selectedExerciseId;
  final void Function(Exercise exercise) onSelect;

  /// Number of exercises shown per page (the grid is 3 columns wide).
  final int pageSize;

  const ExerciseLibraryPicker({
    super.key,
    required this.exercises,
    required this.selectedExerciseId,
    required this.onSelect,
    this.pageSize = 6,
  });

  @override
  State<ExerciseLibraryPicker> createState() => _ExerciseLibraryPickerState();
}

class _ExerciseLibraryPickerState extends State<ExerciseLibraryPicker> {
  int _page = 0;
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  /// Exercises matching the current search query (or all, when empty).
  List<Exercise> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.exercises;
    return widget.exercises
        .where((e) => e.name.toLowerCase().contains(q))
        .toList();
  }

  int get _pageCount =>
      _filtered.isEmpty ? 1 : (_filtered.length / widget.pageSize).ceil();

  List<Exercise> get _visible =>
      _filtered.skip(_page * widget.pageSize).take(widget.pageSize).toList();

  @override
  void didUpdateWidget(covariant ExerciseLibraryPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset to the first page (and clear the search) when the category changes
    // (e.g. Body Weight → Gym), but keep the current page for selection/rebuilds
    // of the same list.
    if (!identical(oldWidget.exercises, widget.exercises)) {
      _page = 0;
      _query = '';
      _searchController.clear();
    } else if (_page >= _pageCount) {
      _page = _pageCount - 1;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    if (page < 0 || page >= _pageCount) return;
    setState(() => _page = page);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
      _page = 0;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _query = '';
      _page = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Pilih latihan'),
        const SizedBox(height: 12),
        TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari latihan…',
            prefixIcon: const Icon(Icons.search, size: 22),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: _clearSearch,
                    tooltip: 'Hapus pencarian',
                  ),
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const _EmptySearch()
        else ...[
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.82,
            children: [
              for (final e in _visible)
                ExerciseTile(
                  exercise: e,
                  selected: e.id == widget.selectedExerciseId,
                  onTap: () => widget.onSelect(e),
                ),
            ],
          ),
          if (_pageCount > 1) ...[
            const SizedBox(height: 14),
            _Pager(page: _page, pageCount: _pageCount, onChanged: _goTo),
          ],
        ],
      ],
    );
  }
}

/// Prev/next arrows and page dots used to page through the exercise grid.
class _Pager extends StatelessWidget {
  final int page;
  final int pageCount;
  final void Function(int page) onChanged;

  const _Pager({
    required this.page,
    required this.pageCount,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _Arrow(
          icon: Icons.chevron_left,
          enabled: page > 0,
          onTap: page > 0 ? () => onChanged(page - 1) : null,
        ),
        const SizedBox(width: 12),
        for (var i = 0; i < pageCount; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: i == page ? 20 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == page ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
        const SizedBox(width: 12),
        _Arrow(
          icon: Icons.chevron_right,
          enabled: page < pageCount - 1,
          onTap: page < pageCount - 1 ? () => onChanged(page + 1) : null,
        ),
      ],
    );
  }
}

/// Shown when a search query matches no exercises.
class _EmptySearch extends StatelessWidget {
  const _EmptySearch();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 36, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text(
            'Tidak ada latihan yang cocok',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback? onTap;

  const _Arrow({required this.icon, required this.enabled, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: enabled ? AppColors.greenSoft : AppColors.surfaceAlt,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          size: 22,
          color: enabled ? AppColors.greenDeep : AppColors.textMuted,
        ),
      ),
    );
  }
}
