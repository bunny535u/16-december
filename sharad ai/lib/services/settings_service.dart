import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/chat_message.dart';

class SettingsService extends ChangeNotifier {
  static const _kApiKey = 'gemini_api_key';
  static const _kChatModel = 'gemini_chat_model';
  static const _kImageModel = 'gemini_image_model';
  static const _kReplyMode = 'reply_length_mode';
  static const _kThemeMode = 'app_theme_mode';
  static const _kChatSessions = 'chat_sessions_v1';
  static const _kTotalMala = 'total_mala_count';
  static const _kCurrentBead = 'current_mala_bead';

  SharedPreferences? _prefs;

  String _apiKey = '';
  String _chatModel = AppConstants.defaultChatModel;
  String _imageModel = AppConstants.defaultImageEditModel;
  ReplyLengthMode _replyMode = ReplyLengthMode.auto;
  ThemeMode _themeMode = ThemeMode.dark;
  List<ChatSession> _sessions = [];
  int _totalMalaCount = 0;
  int _currentBeadCount = 0;

  String get apiKey => _apiKey;
  bool get hasApiKey => _apiKey.trim().isNotEmpty;
  String get chatModel => _chatModel;
  String get imageModel => _imageModel;
  ReplyLengthMode get replyMode => _replyMode;
  ThemeMode get themeMode => _themeMode;
  List<ChatSession> get sessions => List.unmodifiable(_sessions);
  int get totalMalaCount => _totalMalaCount;
  int get currentBeadCount => _currentBeadCount;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _apiKey = _prefs?.getString(_kApiKey) ?? '';
    final savedChat = _prefs?.getString(_kChatModel);
    if (savedChat == null ||
        savedChat.isEmpty ||
        savedChat == 'gemini-2.5-flash' ||
        savedChat == 'gemini-2.0-flash') {
      _chatModel = AppConstants.defaultChatModel;
      await _prefs?.setString(_kChatModel, _chatModel);
    } else {
      _chatModel = savedChat;
    }

    final savedImage = _prefs?.getString(_kImageModel);
    if (savedImage == null ||
        savedImage.isEmpty ||
        savedImage == 'gemini-2.5-flash-image') {
      _imageModel = AppConstants.defaultImageEditModel;
      await _prefs?.setString(_kImageModel, _imageModel);
    } else {
      _imageModel = savedImage;
    }

    final replyIndex = _prefs?.getInt(_kReplyMode) ?? 0;
    _replyMode = ReplyLengthMode.values[
        replyIndex.clamp(0, ReplyLengthMode.values.length - 1)];

    final themeIndex = _prefs?.getInt(_kThemeMode) ?? 2; // 2 = dark default
    _themeMode = ThemeMode.values[themeIndex.clamp(0, ThemeMode.values.length - 1)];

    _totalMalaCount = _prefs?.getInt(_kTotalMala) ?? 0;
    _currentBeadCount = _prefs?.getInt(_kCurrentBead) ?? 0;

    final rawSessions = _prefs?.getString(_kChatSessions);
    if (rawSessions != null && rawSessions.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawSessions) as List<dynamic>;
        _sessions = decoded
            .map((e) => ChatSession.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _sessions = [];
      }
    }
    notifyListeners();
  }

  Future<void> setApiKey(String value) async {
    _apiKey = value.trim();
    await _prefs?.setString(_kApiKey, _apiKey);
    notifyListeners();
  }

  Future<void> setChatModel(String model) async {
    _chatModel = model;
    await _prefs?.setString(_kChatModel, model);
    notifyListeners();
  }

  Future<void> setImageModel(String model) async {
    _imageModel = model;
    await _prefs?.setString(_kImageModel, model);
    notifyListeners();
  }

  Future<void> setReplyMode(ReplyLengthMode mode) async {
    _replyMode = mode;
    await _prefs?.setInt(_kReplyMode, mode.index);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs?.setInt(_kThemeMode, mode.index);
    notifyListeners();
  }

  Future<void> saveSession(ChatSession session) async {
    final idx = _sessions.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      _sessions[idx] = session;
    } else {
      _sessions.insert(0, session);
    }
    if (_sessions.length > 30) {
      _sessions = _sessions.sublist(0, 30);
    }
    await _persistSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    await _persistSessions();
    notifyListeners();
  }

  Future<void> _persistSessions() async {
    final encoded = jsonEncode(_sessions.map((s) => s.toJson()).toList());
    await _prefs?.setString(_kChatSessions, encoded);
  }

  Future<void> updateMalaProgress(int currentBead, int totalMalas) async {
    _currentBeadCount = currentBead;
    _totalMalaCount = totalMalas;
    await _prefs?.setInt(_kCurrentBead, currentBead);
    await _prefs?.setInt(_kTotalMala, totalMalas);
    notifyListeners();
  }
}
