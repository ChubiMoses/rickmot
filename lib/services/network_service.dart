import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Lightweight connectivity check using DNS lookup (zero extra dependencies).
class NetworkService {
  const NetworkService();

  Future<bool> hasConnection({String host = 'rickandmortyapi.com'}) async {
    try {
      final result = await InternetAddress.lookup(host)
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on Exception {
      return false;
    }
  }
}

final networkServiceProvider = Provider<NetworkService>(
  (_) => const NetworkService(),
);
