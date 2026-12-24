import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:flutter/material.dart';

import 'data/local_storage.dart';
import 'ui/app_state.dart';
import 'ui/screens/my_lists_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const OfflineTodoApp());
}

class OfflineTodoApp extends StatefulWidget {
  const OfflineTodoApp({super.key, this.storage, this.clock});
  final LocalStorage? storage;
  final DateTime Function()? clock;
  @override
  State<OfflineTodoApp> createState() => _OfflineTodoAppState();
}

class _OfflineTodoAppState extends State<OfflineTodoApp>
    with WidgetsBindingObserver {
  AppState? _state;
  String? _openingError;
  Timer? _timer;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_open());
  }

  Future<void> _open() async {
    setState(() => _openingError = null);
    try {
      final storage = widget.storage ?? await LocalStorage.open();
      if (!mounted) return;
      final state = AppState(storage, clock: widget.clock);
      setState(() => _state = state);
      await state.initialize();
      if (mounted) _scheduleRefresh();
    } catch (error, stack) {
      debugPrint('Could not open local storage: $error\n$stack');
      if (mounted) {
        setState(
          () => _openingError = kIsWeb
              ? 'Browser storage is unavailable. Allow site data in your browser, then retry.'
              : 'Could not open local storage. Stop and restart the app, then retry.',
        );
      }
    }
  }

  void _scheduleRefresh() {
    _timer?.cancel();
    final now = _state!.clock();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    _timer = Timer(
      tomorrow.difference(now),
      () => unawaited(_refreshAndSchedule()),
    );
  }

  Future<void> _refreshAndSchedule() async {
    if (!mounted || _state == null) return;
    if (_state!.busy) {
      _timer?.cancel();
      _timer = Timer(
        const Duration(seconds: 1),
        () => unawaited(_refreshAndSchedule()),
      );
      return;
    }
    await _state!.refresh();
    if (mounted) _scheduleRefresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refreshAndSchedule());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _state?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    return MaterialApp(
      title: 'My Lists',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: false),
      builder: (context, child) =>
          state == null ? child! : AppScope(state: state, child: child!),
      home: state == null
          ? Scaffold(
              backgroundColor: Colors.grey[100]!,
              body: Center(
                child: _openingError == null
                    ? CircularProgressIndicator(color: Colors.blue[700]!)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _openingError!,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blue[700]!,
                              textStyle: const TextStyle(
                                fontFamily: 'Roboto',
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            onPressed: _open,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
              ),
            )
          : AnimatedBuilder(
              animation: state,
              builder: (context, _) {
                if (!state.ready) {
                  return Scaffold(
                    backgroundColor: Colors.grey[100]!,
                    body: Center(
                      child: state.busy
                          ? CircularProgressIndicator(color: Colors.blue[700]!)
                          : Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    state.error ?? 'Could not load your lists.',
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.blue[700]!,
                                      textStyle: const TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onPressed: state.initialize,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  );
                }
                return const MyListsScreen();
              },
            ),
    );
  }
}
