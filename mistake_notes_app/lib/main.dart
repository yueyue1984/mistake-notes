import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'screens/stats_screen.dart';

void main() => runApp(const MistakeBookApp());

/// 应用入口：配置主题 + 底部导航骨架
class MistakeBookApp extends StatelessWidget {
  const MistakeBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '小错题本',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        // 护眼浅色背景，适合孩子长时间看
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
      ),
      home: const MainShell(),
    );
  }
}

/// 底部导航容器：首页 / 学情 两个 Tab
/// 录入页、详情页、练习页都是从首页 push 出来的子页面。
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  final List<Widget> _pages = const [
    HomeScreen(),
    StatsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: '首页'),
          BottomNavigationBarItem(icon: Icon(Icons.insert_chart), label: '学情'),
        ],
      ),
    );
  }
}
