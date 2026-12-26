import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:convert';

import 'package:TopsOJ/main_page/index_providers.dart';
import 'package:TopsOJ/basic_func.dart';
import 'package:TopsOJ/login_page.dart';
import 'package:TopsOJ/basic/ui_basic.dart';
import 'package:TopsOJ/template.dart';
import 'package:TopsOJ/main_page/main_split_scope.dart';
import 'package:TopsOJ/main_page/liquid_glass_metrics_hook.dart';

class Problems extends ConsumerStatefulWidget {
  const Problems({super.key});

  @override
  _ProblemsState createState() => _ProblemsState();
}

class _ProblemsState extends ConsumerState<Problems> {
  static const List<({String group, List<String> items})> _categoryGroups = [
    (
      group: 'AMC',
      items: [
        'AMC 10',
        'AMC 10A',
        'AMC 10B',
        'AMC 10P',
        'AMC 12',
        'AMC 12A',
        'AMC 12B',
        'AMC 12P',
        'AMC 8',
        'AMC Practice #1',
      ],
    ),
    (
      group: 'AIME',
      items: [
        'AIME',
        'AIME I',
        'AIME II',
      ],
    ),
    (
      group: 'AHSME / AJHSME',
      items: [
        'AHSME',
        'AJHSME',
      ],
    ),
    (
      group: 'CEMC (Waterloo)',
      items: [
        'Cayley',
        'Fermat',
        'Gauss 7',
        'Gauss 8',
        'Pascal',
      ],
    ),
    (
      group: 'Other',
      items: [
        'Canada Math Contest',
        'Classics',
        'Munch Series',
        'Practice',
        'Problem of the Day',
        'TopsOJ Summer 2025 Guts Round',
        'TopsOJ Summer 2025 Individual Round',
        'TopsOJ Summer 2025 Team Round',
        'User Authored',
      ],
    ),
  ];

  static final Set<String> _validCategories = {
    for (final group in _categoryGroups) ...group.items,
  };

  static const List<({String? value, String label})> _orderOptions = [
    (value: null, label: 'Default'),
    (value: 'name', label: 'Name'),
    (value: 'category', label: 'Category'),
    (value: 'points', label: 'Points'),
    (value: 'solves', label: 'Solves'),
    (value: 'upvotes', label: 'Upvotes'),
    (value: 'difficulty', label: 'Difficulty'),
  ];

  RangeValues _pointRange = const RangeValues(1, 10);
  final TextEditingController _problemIdController = TextEditingController();
  int _page = 1;
  int _problems_cnt = 3;
  int _solved = 1; // 0 - only fetch unsolved problems, 1 - no restrictions, 2 - only solved problems
  String? _category;
  String? _orderBy;
  bool _orderDesc = false;
  bool _silly = false;
  bool _bookmarked = false;
  BuildContext? _glassContext;

  List<dynamic> _problem_ids = [
    {'id': "02_amc10A_p01", 'name': '2002 AMC 10A problem 1'},
    {'id': "03_amc12A_p01", 'name': '2003 AMC 12A problem 1'},
    {'id': "04_amc12A_p02", 'name': '2004 AMC 12A problem 2'},
  ]; // changed by the _getProblems function

  // 题目列表背景，给筛选面板和翻页胶囊做液态玻璃折射。
  final GlobalKey _problemsListKey = GlobalKey();

  Future<void> _getProblems() async {
    List<String> solvelist = ['false', 'none', 'true'];
    final bool needsLogin = solvelist[_solved] != "none" || _silly || _bookmarked;
    if (needsLogin && (await checkLogin()) == null) {
      final success = await popLogin(context);
      if (success != true) {
        setState(() {
          _solved = 1;
          _silly = false;
          _bookmarked = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You need to log in to filter by solved, sillied, or bookmarked'),
          ),
        );
        return;
      }
    }

    final String? orderParam = _orderBy == null
        ? null
        : (_orderDesc ? '-$_orderBy' : _orderBy);

    final jsonData = await fetchFilterProblems(
      _problemIdController.text.trim(),
      solvelist[_solved],
      '$_page',
      '${_pointRange.end.round()}',
      '${_pointRange.start.round()}',
      category: _category,
      order: orderParam,
      silly: _silly,
      bookmarked: _bookmarked,
    );

    if (jsonData['statusCode'] == 200) {
      setState(() {
        _problem_ids = jsonData['data']['problems'];
        _problems_cnt = jsonData['data']['length'][0]['cnt'];
      });
      LiquidGlassScope.notifyUpdate(context);
      if (_glassContext != null) LiquidGlassScope.notifyUpdate(_glassContext!);
      return;
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Search Error: ${jsonData['statusCode']} ${jsonData['message']}'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
  }

  void _gotoProblem([String? id]) {
    final String problemId = (id ?? "");
    print("problem id:" + problemId);
    if (problemId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a problem ID')),
      );
      return;
    }
    // 从主壳层点进题目：宽屏进右栏，窄屏由壳层整页盖住。
    // 不在壳层里时（理论上不会发生）退回普通全屏 push。
    MainSplitScope.openProblem(context, problemId);
  }

  List<Widget> _render() {
    List<Widget> widgets = [];
    for (Map<String, dynamic> problem in _problem_ids) {
      widgets.add(
        ListTile(
          title: Text(problem['name']),
          subtitle: Text(problem['id']),
          leading: problem['solved'] == 1
              ? Icon(Icons.check, color: Colors.green, size: 24)
              : (problem['solved'] == 0
                  ? Icon(Icons.clear, color: Colors.red, size: 24)
                  : Icon(Icons.book)),
          onTap: () {
            _gotoProblem(problem['id']);
          },
        ),
      );
    }
    return widgets;
  }

  List<DropdownMenuItem<String?>> _buildCategoryMenuItems(BuildContext context) {
    final List<DropdownMenuItem<String?>> items = [
      const DropdownMenuItem<String?>(
        value: null,
        child: Text('All'),
      ),
    ];
    final Color headerColor = Theme.of(context).colorScheme.onSurfaceVariant;
    for (final group in _categoryGroups) {
      items.add(
        DropdownMenuItem<String?>(
          enabled: false,
          value: '__header_${group.group}__',
          child: Text(
            group.group,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: headerColor,
            ),
          ),
        ),
      );
      for (final cat in group.items) {
        items.add(
          DropdownMenuItem<String?>(
            value: cat,
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(cat, overflow: TextOverflow.ellipsis),
            ),
          ),
        );
      }
    }
    return items;
  }

  List<Widget> _buildSelectedCategoryWidgets() {
    final List<Widget> widgets = [
      const Align(
        alignment: Alignment.centerLeft,
        child: Text('All', overflow: TextOverflow.ellipsis),
      ),
    ];
    for (final group in _categoryGroups) {
      widgets.add(const SizedBox.shrink());
      for (final cat in group.items) {
        widgets.add(
          Align(
            alignment: Alignment.centerLeft,
            child: Text(cat, overflow: TextOverflow.ellipsis),
          ),
        );
      }
    }
    return widgets;
  }

  Widget _buildFilter() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text("Category: "),
              Expanded(
                child: DropdownButton<String?>(
                  value: _category,
                  isExpanded: true,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  underline: Container(
                    height: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                  selectedItemBuilder: (context) => _buildSelectedCategoryWidgets(),
                  items: _buildCategoryMenuItems(context),
                  onChanged: (String? newValue) {
                    if (newValue != null && newValue.startsWith('__header_')) {
                      return;
                    }
                    setState(() {
                      _category = newValue;
                      _page = 1;
                    });
                    _getProblems();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text("Order: "),
              Expanded(
                child: DropdownButton<String?>(
                  value: _orderBy,
                  isExpanded: true,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  underline: Container(
                    height: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                  items: _orderOptions
                      .map(
                        (opt) => DropdownMenuItem<String?>(
                          value: opt.value,
                          child: Text(opt.label),
                        ),
                      )
                      .toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _orderBy = newValue;
                      _page = 1;
                    });
                    _getProblems();
                  },
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _orderDesc ? 'Desc' : 'Asc',
                style: TextStyle(
                  fontSize: 13,
                  color: _orderBy == null
                      ? Theme.of(context).disabledColor
                      : null,
                ),
              ),
              Switch(
                value: _orderDesc,
                onChanged: _orderBy == null
                    ? null
                    : (bool value) {
                        setState(() {
                          _orderDesc = value;
                          _page = 1;
                        });
                        _getProblems();
                      },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text("Filter by solved: "),
              Expanded(
                child: DropdownButton<int>(
                  value: _solved, // 当前选中值 (0,1,2)
                  isExpanded: true, // 让下拉菜单占满宽度
                  elevation: 4,
                  borderRadius: BorderRadius.circular(8),
                  underline: Container(
                    height: 2,
                    color: Theme.of(context).primaryColor,
                  ),
                  items: const [
                    DropdownMenuItem<int>(
                      value: 0,
                      child: Text('Incorrect'),
                    ),
                    DropdownMenuItem<int>(
                      value: 1,
                      child: Text('All'),
                    ),
                    DropdownMenuItem<int>(
                      value: 2,
                      child: Text('Correct'),
                    ),
                  ],
                  onChanged: (int? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _solved = newValue;
                        _page = 1;
                      });
                      _getProblems();
                    }
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 6,
            children: [
              FilterChip(
                label: const Text('Sillied'),
                selected: _silly,
                onSelected: (bool selected) {
                  setState(() {
                    _silly = selected;
                    _page = 1;
                  });
                  _getProblems();
                },
              ),
              FilterChip(
                label: const Text('Bookmarked'),
                selected: _bookmarked,
                onSelected: (bool selected) {
                  setState(() {
                    _bookmarked = selected;
                    _page = 1;
                  });
                  _getProblems();
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Text("Filter by points: "),
              Expanded(
                child: RangeSlider(
                  min: 1,
                  max: 10,
                  divisions: 9, // 可选：分成多少段（整数步长）
                  labels: RangeLabels(
                    _pointRange.start.round().toString(),
                    _pointRange.end.round().toString(),
                  ),
                  values: _pointRange,
                  onChanged: (RangeValues values) {
                    setState(() {
                      _pointRange = values;
                      _page = 1;
                    });
                    _getProblems();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _problemIdController,
            decoration: const InputDecoration(
              labelText: 'Enter Problem Name/ID',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              _page = 1;
              _getProblems();
            },
          ),
        ],
      ),
    );
  }

  /// 翻页按钮跟 ranking page 的胶囊一致：左右 IconButton，中间页码。
  Widget _buildPageSwitcher() {
    final int totalPages = _problems_cnt == 0 ? 1 : (_problems_cnt / 10).ceil();
    return LiquidGlassContainer(
      height: 52,
      borderRadius: 26,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            if (_page > 1)
              IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  setState(() {
                    _page = _page - 1;
                  });
                  _getProblems();
                },
              )
            else
              const SizedBox(width: 48),
            const Spacer(),
            Text(
              'Page $_page/$totalPages',
              style: const TextStyle(fontSize: 16),
            ),
            const Spacer(),
            if (_page * 10 < _problems_cnt)
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () {
                  setState(() {
                    _page = _page + 1;
                  });
                  _getProblems();
                },
              )
            else
              const SizedBox(width: 48),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<String?>(
      mainPageProvider.select((state) => state.problem_category),
      (prev, next) {
        if (next == null) return;

        if (_validCategories.contains(next)) {
          setState(() {
            _category = next;
            _page = 1;
          });
          _getProblems();
        }

        ref.read(mainPageProvider.notifier).update(
          (state) => state.copyWith(clearProblemCategory: true),
        );
      },
    );

    final double topSafe = MediaQuery.paddingOf(context).top;
    final double safeBottom = MediaQuery.paddingOf(context).bottom;
    final double bottomInset = safeBottom < 12 ? 12 : safeBottom;
    // MainPage 底部导航：top 4 + 高度 64 + 底部安全区，再留一点缝。
    final double aboveNav = 4 + bottomInset + 8;
    // 悬浮顶栏占 status bar 以下 60（见 main.dart 的 liquid app bar）。
    const double capsuleHeight = 52;
    final double capsuleTop = topSafe + 8;
    final double screenHeight = MediaQuery.sizeOf(context).height;

    return LiquidGlassScope(
      repaintBoundaryKey: _problemsListKey,
      child: Builder(
        builder: (glassContext) {
          _glassContext = glassContext;
          return LiquidGlassMetricsHook(
            child: Stack(
              children: [
                NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollUpdateNotification) {
                      // 内层 scope 管筛选/翻页玻璃，外层 scope 管主界面顶栏和底栏。
                      LiquidGlassScope.notifyUpdate(glassContext);
                      LiquidGlassScope.notifyUpdate(context);
                    }
                    return false;
                  },
                  child: RepaintBoundary(
                    key: _problemsListKey,
                    child: ListView(
                      // 列表本身铺满屏幕；padding 只是让首尾能滚出顶栏、翻页胶囊和底部筛选。
                      padding: EdgeInsets.only(
                        top: capsuleTop + capsuleHeight + 12,
                        bottom: aboveNav + screenHeight * 0.3 + 48,
                      ),
                      children: _render(),
                    ),
                  ),
                ),
                Positioned(
                  top: capsuleTop,
                  left: 16,
                  right: 16,
                  child: _buildPageSwitcher(),
                ),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: aboveNav,
                  child: StretchableLiquidGlass(
                    defaultSplit: 0.3,
                    maxSplit: 0.6,
                    child: _buildFilter(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
