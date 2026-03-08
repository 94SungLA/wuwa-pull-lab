import 'dart:convert';
import 'dart:io';

class KeyValueStorage {
  static final String _bannerFeedPath =
      '${Directory.systemTemp.path}/wuwa_banner_feed_cache.json';

  Future<void> saveBannerFeed(Map<String, dynamic> jsonMap) async {
    final file = File(_bannerFeedPath);
    await file.writeAsString(jsonEncode(jsonMap), flush: true);
  }

  Future<Map<String, dynamic>?> loadBannerFeed() async {
    final file = File(_bannerFeedPath);
    if (!await file.exists()) {
      return null;
    }

    final raw = await file.readAsString();
    if (raw.isEmpty) {
      return null;
    }

    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return null;
  }
}
