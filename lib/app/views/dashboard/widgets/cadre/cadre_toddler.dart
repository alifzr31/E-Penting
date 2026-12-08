import 'dart:async' show Timer;

import 'package:e_penting/app/cubits/toddler/toddler_cubit.dart';
import 'package:e_penting/app/views/dashboard/widgets/cadre/toddler/cadre_toddler_filter_section.dart';
import 'package:e_penting/app/views/dashboard/widgets/cadre/toddler/cadre_toddler_header_section.dart';
import 'package:e_penting/app/views/dashboard/widgets/cadre/toddler/cadre_toddler_list_section.dart';
import 'package:e_penting/app/widgets/base_refresh_indicator.dart';
import 'package:e_penting/app/widgets/feature_highlight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CadreToddler extends StatefulWidget {
  const new({required this.isActive, super.key});

  final bool isActive;

  @override
  State<CadreToddler> createState() => _CadreToddlerState();
}

class _CadreToddlerState extends State<CadreToddler> {
  bool _guideShown = false;
  final _scrollController = ScrollController();
  final _keywordController = TextEditingController();
  final _searchKey = GlobalKey();
  final _filterKey = GlobalKey();
  final _addKey = GlobalKey();
  String? _keyword;
  Timer? _searchDebounce;
  final List<String> _rangeMonthAge = const [
    'all',
    '0-6',
    '7-12',
    '13-24',
    '25-36',
    '37-48',
  ];
  String? _selectedRangeMonthAge;

  Future<void> _initToddlerData() async {
    _selectedRangeMonthAge ??= _rangeMonthAge.first;
    setState(() {});

    final toddlerCubit = context.read<ToddlerCubit>();

    toddlerCubit.refetchToddlers(rangeMonthAge: _selectedRangeMonthAge);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final currentScroll = _scrollController.position.pixels;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final cubit = context.read<ToddlerCubit>();
    final hasMore = cubit.state.hasMoreToddler;

    // Jangan mulai halaman baru saat masih ada request berjalan — itu akan
    // membatalkan request yang sedang aktif (cancel token sama).
    if (cubit.state.toddlerStatus == .loading || !hasMore) return;

    if (currentScroll == maxScroll) {
      cubit.fetchToddlers(rangeMonthAge: _selectedRangeMonthAge);
    }
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      final toddlerCubit = context.read<ToddlerCubit>();

      toddlerCubit.refetchToddlers(
        keyword: _keyword,
        rangeMonthAge: _selectedRangeMonthAge,
      );
    });
  }

  void _onSearchToddler(String? keyword) {
    _keyword = keyword;
    if (_selectedRangeMonthAge != null &&
        _selectedRangeMonthAge != _rangeMonthAge.first) {
      _selectedRangeMonthAge = _rangeMonthAge.first;
    }
    setState(() {});

    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ToddlerCubit>().refetchToddlers(keyword: _keyword);
    });
  }

  void _onSelectedRangeMonthDate(String rangeMonthAge) {
    setState(() {
      _selectedRangeMonthAge = rangeMonthAge;
    });

    context.read<ToddlerCubit>().refetchToddlers(
      rangeMonthAge: _selectedRangeMonthAge,
    );
  }

  void _onToddlerCreated() {
    _keyword = null;
    _keywordController.clear();
    _selectedRangeMonthAge = _rangeMonthAge.first;
    setState(() {});

    // Reset search & filter, lalu fetch ulang list penuh agar balita baru
    // langsung muncul tanpa user harus pull-to-refresh.
    context.read<ToddlerCubit>().refetchToddlers();
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowGuide());
  }

  @override
  void didUpdateWidget(covariant CadreToddler oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _initToddlerData();
      });
      _maybeShowGuide();
    }
  }

  void _maybeShowGuide() {
    if (_guideShown || !widget.isActive || !mounted) return;
    _guideShown = true;

    showFeatureHighlight(
      context: context,
      featureKey: 'cadre_toddler',
      targets: [
        featureTarget(
          identify: 'filter',
          key: _filterKey,
          title: 'Filter Balita Berdasarkan Rentang Usia',
          description:
              'Untuk menampilkan data balita pada rentang usia tertentu saja, silakan tekan pada tombol rentang usia yang diinginkan',
        ),
        featureTarget(
          identify: 'search',
          key: _searchKey,
          title: 'Cari Data Balita',
          description:
              'Untuk mencari data balita, ketikkan nama balita yang ingin dicari, lalu tekan enter',
        ),
        featureTarget(
          identify: 'add',
          key: _addKey,
          title: 'Balita Baru',
          description: 'Untuk menambahkan balita baru, tekan tombol ini',
        ),
      ],
    );
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _keywordController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CadreToddlerHeaderSection(
          keywordController: _keywordController,
          onSearchToddler: _onSearchToddler,
          onToddlerCreated: _onToddlerCreated,
          searchKey: _searchKey,
          addKey: _addKey,
        ),
        Expanded(
          child: BaseRefreshIndicator(
            onRefresh: _onRefresh,
            child: Column(
              children: [
                if (_keyword == null || (_keyword?.isEmpty ?? false)) ...[
                  CadreToddlerFilterSection(
                    rangeMonthAge: _rangeMonthAge,
                    selectedRangeMonthAge: _selectedRangeMonthAge,
                    onSelectedRangeMonthAge: _onSelectedRangeMonthDate,
                    filterKey: _filterKey,
                  ),
                ],
                CadreToddlerListSection(
                  scrollController: _scrollController,
                  keyword: _keyword,
                  selectedRangeMonthAge: _selectedRangeMonthAge,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
