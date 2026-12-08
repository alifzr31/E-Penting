import 'dart:async' show Timer;

import 'package:e_penting/app/cubits/immunization/immunization_cubit.dart';
import 'package:e_penting/app/views/dashboard/widgets/cadre/immunization/cadre_immunization_header_section.dart';
import 'package:e_penting/app/views/dashboard/widgets/cadre/immunization/cadre_immunization_list_section.dart';
import 'package:e_penting/app/widgets/feature_highlight.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CadreImmunization extends StatefulWidget {
  const new({required this.isActive, super.key});

  final bool isActive;

  @override
  State<CadreImmunization> createState() => _CadreImmunizationState();
}

class _CadreImmunizationState extends State<CadreImmunization> {
  bool _guideShown = false;
  final _keywordController = TextEditingController();
  final _searchKey = GlobalKey();
  final _filterKey = GlobalKey();
  final _addKey = GlobalKey();
  String? _keyword;
  Timer? _searchDebounce;
  DateTime? _selectedMonthYear;
  final _scrollController = ScrollController();

  Future<void> _initMeasurementData() async {
    final immunizationCubit = context.read<ImmunizationCubit>();

    immunizationCubit.refetchImmunizations(
      month: _selectedMonthYear?.month,
      year: _selectedMonthYear?.year,
    );
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final currentScroll = _scrollController.position.pixels;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final hasMore = context.read<ImmunizationCubit>().state.hasMoreImmunization;

    if (currentScroll == maxScroll && hasMore) {
      context.read<ImmunizationCubit>().fetchImmunizations(
        month: _selectedMonthYear?.month,
        year: _selectedMonthYear?.year,
      );
    }
  }

  Future<void> _onRefresh() async {
    await Future.delayed(const Duration(milliseconds: 2500), () {
      if (!mounted) return;

      final immunizationCubit = context.read<ImmunizationCubit>();

      immunizationCubit.refetchImmunizations(
        keyword: _keyword,
        month: _selectedMonthYear?.month,
        year: _selectedMonthYear?.year,
      );
    });
  }

  void _onSearchImmunization(String? keyword) {
    _keyword = keyword;
    if (_selectedMonthYear != null) {
      _selectedMonthYear = null;
    }
    setState(() {});

    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();

    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<ImmunizationCubit>().refetchImmunizations(keyword: _keyword);
    });
  }

  void _onSelectedMonthYear(DateTime monthYear) {
    setState(() {
      _selectedMonthYear = monthYear;
    });

    context.read<ImmunizationCubit>().refetchImmunizations(
      month: _selectedMonthYear?.month,
      year: _selectedMonthYear?.year,
    );
  }

  void _onRemoveSelectedMonthYear() {
    setState(() {
      _selectedMonthYear = null;
    });

    context.read<ImmunizationCubit>().refetchImmunizations(
      month: _selectedMonthYear?.month,
      year: _selectedMonthYear?.year,
    );
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShowGuide());
  }

  @override
  void didUpdateWidget(covariant CadreImmunization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _initMeasurementData();
      });
      _maybeShowGuide();
    }
  }

  void _maybeShowGuide() {
    if (_guideShown || !widget.isActive || !mounted) return;
    _guideShown = true;

    showFeatureHighlight(
      context: context,
      featureKey: 'cadre_immunization',
      targets: [
        featureTarget(
          identify: 'filter',
          key: _filterKey,
          title: 'Filter Bulan',
          description:
              'Untuk menampilkan data imunisasi pada bulan tertentu saja, silakan tekan tombol ini, lalu pilih bulan dan tahun yang diinginkan',
        ),
        featureTarget(
          identify: 'search',
          key: _searchKey,
          title: 'Cari Data Imunisasi',
          description:
              'Untuk mencari data imunisasi, ketikkan nama balita yang ingin dicari, lalu tekan enter',
        ),
        featureTarget(
          identify: 'add',
          key: _addKey,
          title: 'Imunisasi Baru',
          description: 'Untuk menambahkan imunisasi baru, tekan tombol ini',
        ),
      ],
    );
  }

  @override
  void dispose() {
    _keywordController.dispose();
    _searchDebounce?.cancel();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CadreImmunizationHeaderSection(
          keywordController: _keywordController,
          keyword: _keyword,
          onSearchImmunization: _onSearchImmunization,
          selectedMonthYear: _selectedMonthYear,
          onSelectedMonthYear: _onSelectedMonthYear,
          onRemoveSelectedMonthYear: _onRemoveSelectedMonthYear,
          searchKey: _searchKey,
          filterKey: _filterKey,
          addKey: _addKey,
        ),
        CadreImmunizationListSection(
          keyword: _keyword,
          selectedMonthYear: _selectedMonthYear,
          onRefresh: _onRefresh,
          scrollController: _scrollController,
        ),
      ],
    );
  }
}
