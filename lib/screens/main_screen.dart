// lib/screens/main_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'home_screen.dart';
import 'laporan_screen.dart';
import 'dokumen_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  // GlobalKey agar bisa mengontrol LaporanScreen dari luar
  final GlobalKey<LaporanScreenState> _laporanKey =
      GlobalKey<LaporanScreenState>();

  // Screens dibuat sekali di initState agar GlobalKey tidak conflict
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      HomeScreen(
        onBuatLaporan: () => _switchToLaporan(subTab: 1),
        onDokumenKebijakan: () => _switchTab(2),
        onStatusLaporan: () => _switchToLaporan(subTab: 0),
      ),
      LaporanScreen(key: _laporanKey),
      const DokumenScreen(),
    ];
  }

  /// Pindah ke tab tertentu di BottomNavigationBar
  void _switchTab(int index) {
    setState(() => _currentIndex = index);
  }

  /// Pindah ke tab Laporan dan langsung buka sub-tab tertentu (0 = Daftar, 1 = Buat)
  void _switchToLaporan({int subTab = 0}) {
    setState(() => _currentIndex = 1);
    // Tunda sedikit agar widget sudah mount lalu pindah sub-tab
    Future.microtask(() {
      _laporanKey.currentState?.switchSubTab(subTab);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      extendBody: true, // Important for floating navbar
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          height: 65,
          decoration: BoxDecoration(
            color: isDark 
                ? Colors.black.withValues(alpha: 0.6) 
                : Colors.white.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(50),
            border: Border.all(
              color: isDark 
                  ? Colors.white.withValues(alpha: 0.1) 
                  : Colors.black.withValues(alpha: 0.05),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(50),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(0, Icons.home_outlined, Icons.home, 'Beranda'),
                  _buildNavItem(1, Icons.assignment_outlined, Icons.assignment, 'Laporan'),
                  _buildNavItem(2, Icons.folder_outlined, Icons.folder, 'Dokumen'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, IconData activeIcon, String label) {
    final isSelected = _currentIndex == index;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => _switchTab(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected 
              ? (isDark ? Colors.white.withValues(alpha: 0.15) : AppColors.primary.withValues(alpha: 0.1))
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected 
                  ? (isDark ? Colors.white : AppColors.primary) 
                  : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected 
                    ? (isDark ? Colors.white : AppColors.primary) 
                    : theme.textTheme.bodyMedium?.color?.withValues(alpha: 0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
