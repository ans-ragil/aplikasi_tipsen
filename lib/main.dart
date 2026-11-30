import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'models/models.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/login_screen.dart';
import 'screens/shell_screen.dart';
import 'state/app_state.dart';

/// Inisialisasi Firebase TIDAK lagi dilakukan di sini — dipindah ke
/// `AppState.init()` supaya frame pertama langsung tergambar tanpa
/// menunggu jaringan (perbaikan loading lama sebelum halaman login).
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TipsenApp());
}

/// Aplikasi TIPSEN — presensi online karyawan (versi web/Chrome).
class TipsenApp extends StatelessWidget {
  const TipsenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..init(),
      child: MaterialApp(
        title: 'TIPSEN — Presensi Online',
        debugShowCheckedModeBanner: false,
        theme: buildTipsenTheme(),
        home: const _GerbangSesi(),
      ),
    );
  }
}

/// Menentukan layar: memuat → Login → (aplikasi karyawan | portal HC).
class _GerbangSesi extends StatelessWidget {
  const _GerbangSesi();

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    if (!app.siap) {
      // Loading berjenjang (branded) — menyambung mulus dari splash HTML:
      // logo + nama aplikasi + tagline, bukan spinner polos.
      return Scaffold(
        backgroundColor: T.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: T.navy,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF263858).withValues(alpha: 0.28),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text('T',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
              const SizedBox(height: 14),
              const Text('TIPSEN',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 3,
                      color: T.navy)),
              const SizedBox(height: 4),
              const Text('Menyiapkan aplikasi presensi…',
                  style: TextStyle(fontSize: 11.5, color: T.textSecondary)),
              const SizedBox(height: 20),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                    strokeWidth: 2.4, color: T.navy),
              ),
            ],
          ),
        ),
      );
    }

    final Widget layar;
    if (app.sesi == SesiStatus.belumLogin) {
      layar = const LoginScreen(key: ValueKey('login'));
    } else if (app.peran == PeranAkun.adminHC) {
      layar = const AdminShell(key: ValueKey('admin'));
    } else {
      layar = const ShellScreen(key: ValueKey('shell'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: layar,
    );
  }
}
