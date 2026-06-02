import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../routes/app_routes.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final loc = GoRouterState.of(context).uri.toString();
    if (loc.startsWith(AppRoutes.stock))     return 1;
    if (loc.startsWith(AppRoutes.assistant)) return 2;
    if (loc.startsWith(AppRoutes.caregiver)) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentIndex(context);
    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.divider
                  : Colors.grey.shade200,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: current,
          onTap: (i) {
            switch (i) {
              case 0: context.go(AppRoutes.home);      break;
              case 1: context.go(AppRoutes.stock);     break;
              case 2: context.go(AppRoutes.assistant); break;
              case 3: context.go(AppRoutes.caregiver); break;
            }
          },
          items: [
            _navItem(Icons.home_outlined, Icons.home, 'Home', 'ہوم'),
            _navItem(Icons.science_outlined, Icons.science, 'Stock', 'اسٹاک'),
            _navItem(Icons.chat_bubble_outline, Icons.chat_bubble, 'Assistant', 'مددگار'),
            _navItem(Icons.supervisor_account_outlined, Icons.supervisor_account, 'Care Circle', 'نگران'),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _navItem(
      IconData icon, IconData activeIcon, String label, String urdu) =>
      BottomNavigationBarItem(
        icon: Icon(icon),
        activeIcon: Icon(activeIcon),
        label: label,
        tooltip: '$label ($urdu)',
      );
}
