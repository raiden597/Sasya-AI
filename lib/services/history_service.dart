import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/history_entry.dart';
import '../models/crop_result.dart';

/// Scan history: metadata lives in SharedPreferences as JSON, images live as
/// individual files (<id>.jpg) in the app documents directory. Older versions
/// stored images base64-inline in the prefs JSON; loadAll() migrates those to
/// files the first time it sees them.
class HistoryService {
  static const String _key = 'scan_history';
  static const int _maxEntries = 30;

  Future<Directory> _imageDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/history_images');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<void> save(Uint8List imageBytes, CropAnalysisResult result, String lang) async {
    final entries = await loadAll();
    entries.insert(0, HistoryEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      timestamp: DateTime.now(),
      imageBytes: imageBytes,
      result: result,
      lang: lang,
    ));
    final before = entries.map((e) => e.id).toSet();
    _trim(entries);
    final kept = entries.map((e) => e.id).toSet();
    await _deleteImages(before.difference(kept));
    await _persist(entries);
  }

  /// Keeps all pinned entries; trims only unpinned ones beyond the cap.
  void _trim(List<HistoryEntry> entries) {
    var unpinned = 0;
    entries.removeWhere((e) {
      if (e.pinned) return false;
      unpinned++;
      return unpinned > _maxEntries;
    });
  }

  Future<void> _deleteImages(Iterable<String> ids) async {
    final dir = await _imageDir();
    for (final id in ids) {
      try {
        final f = File('${dir.path}/$id.jpg');
        if (await f.exists()) await f.delete();
      } catch (_) {
        // best effort — an orphaned file is harmless
      }
    }
  }

  /// Writes any missing image files, then saves the metadata JSON (no bytes).
  Future<void> _persist(List<HistoryEntry> entries) async {
    final dir = await _imageDir();
    for (final e in entries) {
      final f = File('${dir.path}/${e.id}.jpg');
      if (!await f.exists()) await f.writeAsBytes(e.imageBytes, flush: true);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(entries.map((e) => e.toJson()).toList()));
  }

  Future<List<HistoryEntry>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      final dir = await _imageDir();
      final entries = <HistoryEntry>[];
      var hasLegacyImages = false;
      for (final e in list) {
        try {
          final json = e as Map<String, dynamic>;
          final Uint8List bytes;
          final legacy = json['image'] as String?;
          if (legacy != null && legacy.isNotEmpty) {
            // Pre-migration entry: image is base64 inside the JSON.
            bytes = base64Decode(legacy);
            hasLegacyImages = true;
          } else {
            final f = File('${dir.path}/${json['id']}.jpg');
            if (!await f.exists()) continue; // image lost — drop the entry
            bytes = await f.readAsBytes();
          }
          entries.add(HistoryEntry.fromJson(json, imageBytes: bytes));
        } catch (_) {
          // skip corrupted entry, keep the rest
        }
      }
      // Pinned entries first, each group newest-first.
      entries.sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.timestamp.compareTo(a.timestamp);
      });
      // One-time migration: rewrite with images as files, base64 stripped.
      if (hasLegacyImages) await _persist(entries);
      return entries;
    } catch (_) {
      return [];
    }
  }

  Future<void> togglePin(String id) async {
    final entries = await loadAll();
    for (final e in entries) {
      if (e.id == id) {
        e.pinned = !e.pinned;
        break;
      }
    }
    await _persist(entries);
  }

  Future<void> delete(String id) async {
    final entries = await loadAll();
    entries.removeWhere((e) => e.id == id);
    await _deleteImages([id]);
    await _persist(entries);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
    try {
      final dir = await _imageDir();
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (_) {
      // best effort
    }
  }
}
