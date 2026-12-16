import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/constants/app_constants.dart';
import '../services/gemini_service.dart';
import '../services/settings_service.dart';

class _OverlayItem {
  final String text;
  final Offset position;
  final Color color;
  final double fontSize;

  const _OverlayItem({
    required this.text,
    required this.position,
    required this.color,
    required this.fontSize,
  });

  _OverlayItem copyWith({Offset? position}) => _OverlayItem(
        text: text,
        position: position ?? this.position,
        color: color,
        fontSize: fontSize,
      );
}

class ImageEditorScreen extends StatefulWidget {
  final SettingsService settings;
  final GeminiService geminiService;

  const ImageEditorScreen({
    super.key,
    required this.settings,
    required this.geminiService,
  });

  @override
  State<ImageEditorScreen> createState() => _ImageEditorScreenState();
}

class _ImageEditorScreenState extends State<ImageEditorScreen> {
  final ImagePicker _picker = ImagePicker();
  final GlobalKey _canvasKey = GlobalKey();
  final TextEditingController _aiPromptController = TextEditingController();

  Uint8List? _originalBytes;
  Uint8List? _displayBytes;

  double _brightness = 1.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  String _activeFilter = 'Original';
  int _rotationQuarter = 0;
  bool _flipH = false;
  bool _isProcessing = false;

  final List<_OverlayItem> _overlays = [];

  static const List<String> _filters = [
    'Original',
    'Warm Puja',
    'Golden Aura',
    'Vivid',
    'B&W',
    'Sepia',
  ];

  static const List<String> _dharmikStickers = [
    'ॐ',
    '🪔',
    '🪷',
    '🚩',
    '🙏',
    '🔱',
    '✨',
  ];

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 90,
    );
    if (picked == null) return;
    final bytes = await File(picked.path).readAsBytes();
    if (!mounted) return;
    setState(() {
      _originalBytes = bytes;
      _displayBytes = bytes;
      _brightness = 1.0;
      _contrast = 1.0;
      _saturation = 1.0;
      _activeFilter = 'Original';
      _rotationQuarter = 0;
      _flipH = false;
      _overlays.clear();
    });
  }

  Future<void> _applyLocalEdits() async {
    if (_originalBytes == null) return;
    setState(() => _isProcessing = true);

    final decoded = img.decodeImage(_originalBytes!);
    if (decoded == null) {
      setState(() => _isProcessing = false);
      return;
    }

    img.Image working = img.Image.from(decoded);

    if (_rotationQuarter % 4 != 0) {
      working = img.copyRotate(working, angle: (_rotationQuarter % 4) * 90);
    }
    if (_flipH) {
      working = img.flipHorizontal(working);
    }

    switch (_activeFilter) {
      case 'B&W':
        working = img.grayscale(working);
        break;
      case 'Sepia':
        working = img.sepia(working);
        break;
      case 'Warm Puja':
        working = img.adjustColor(
          working,
          saturation: 1.18,
          brightness: 1.04,
          gamma: 0.94,
        );
        break;
      case 'Golden Aura':
        working = img.sepia(working, amount: 0.35);
        working = img.adjustColor(working, contrast: 1.12, saturation: 1.2);
        break;
      case 'Vivid':
        working = img.adjustColor(working, contrast: 1.16, saturation: 1.35);
        break;
    }

    if (_brightness != 1.0 || _contrast != 1.0 || _saturation != 1.0) {
      working = img.adjustColor(
        working,
        brightness: _brightness,
        contrast: _contrast,
        saturation: _saturation,
      );
    }

    final encoded = Uint8List.fromList(img.encodePng(working));
    if (!mounted) return;
    setState(() {
      _displayBytes = encoded;
      _isProcessing = false;
    });
  }

  Future<void> _runAiMagicEdit() async {
    final instruction = _aiPromptController.text.trim();
    if (_displayBytes == null || instruction.isEmpty) return;

    setState(() => _isProcessing = true);
    try {
      final res = await widget.geminiService.editImage(
        apiKey: widget.settings.apiKey,
        model: widget.settings.imageModel,
        imageBytes: _displayBytes!,
        editInstruction: instruction,
      );
      if (!mounted) return;
      if (res.imageBytes != null) {
        setState(() {
          _originalBytes = res.imageBytes;
          _displayBytes = res.imageBytes;
          _brightness = 1.0;
          _contrast = 1.0;
          _saturation = 1.0;
          _activeFilter = 'Original';
          _rotationQuarter = 0;
          _flipH = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI Magic Edit पूरा हुआ! ✨')),
        );
      } else if (res.text.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res.text)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<File?> _exportRenderedCanvas() async {
    if (_displayBytes == null) return null;
    final boundary =
        _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return null;

    final uiImage = await boundary.toImage(pixelRatio: 2.5);
    final byteData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/sharad_edit_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(byteData.buffer.asUint8List());
    return file;
  }

  Future<void> _saveAndShare({required bool share}) async {
    setState(() => _isProcessing = true);
    final file = await _exportRenderedCanvas();
    if (!mounted) return;
    setState(() => _isProcessing = false);

    if (file == null) return;
    if (share) {
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Edited with Sharad AI Studio 🙏',
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('इमेज सेव हुई: ${file.path}')),
      );
    }
  }

  Future<void> _addTextOverlayDialog() async {
    final textCtrl = TextEditingController(text: 'ॐ नमो भगवते वासुदेवाय');
    final added = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('फोटो पर टेक्स्ट लिखें'),
        content: TextField(
          controller: textCtrl,
          decoration: const InputDecoration(
            hintText: 'जय श्री राम / पं. राकेश शर्मा...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('रद्द करें'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, textCtrl.text.trim()),
            child: const Text('जोड़ें'),
          ),
        ],
      ),
    );

    if (added != null && added.isNotEmpty) {
      setState(() {
        _overlays.add(
          _OverlayItem(
            text: added,
            position: const Offset(40, 40),
            color: AppConstants.sacredGold,
            fontSize: 22,
          ),
        );
      });
    }
  }

  @override
  void dispose() {
    _aiPromptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: const Text('कैमरा (Camera)'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('गैलरी (Gallery)'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _displayBytes == null
              ? _buildEmptyStudio()
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          RepaintBoundary(
                            key: _canvasKey,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: SizedBox(
                                height: 290,
                                width: double.infinity,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Container(color: Colors.black),
                                    Image.memory(
                                      _displayBytes!,
                                      fit: BoxFit.contain,
                                    ),
                                    ..._overlays.asMap().entries.map((entry) {
                                      final i = entry.key;
                                      final ov = entry.value;
                                      return Positioned(
                                        left: ov.position.dx,
                                        top: ov.position.dy,
                                        child: GestureDetector(
                                          onPanUpdate: (d) {
                                            setState(() {
                                              _overlays[i] = ov.copyWith(
                                                position: ov.position + d.delta,
                                              );
                                            });
                                          },
                                          onLongPress: () {
                                            setState(() => _overlays.removeAt(i));
                                          },
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.black38,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              ov.text,
                                              style: TextStyle(
                                                color: ov.color,
                                                fontSize: ov.fontSize,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_isProcessing)
                            const CircularProgressIndicator(
                              color: AppConstants.saffronGold,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Gemini AI Magic Edit bar
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _aiPromptController,
                              decoration: const InputDecoration(
                                hintText:
                                    'AI Edit लिखें (e.g. Add temple diya glow)...',
                                isDense: true,
                                prefixIcon: Icon(Icons.auto_fix_high_rounded),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: _isProcessing ? null : _runAiMagicEdit,
                            child: const Text('AI Edit'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Filters strip
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((f) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(f),
                                selected: _activeFilter == f,
                                onSelected: (_) {
                                  setState(() => _activeFilter = f);
                                  _applyLocalEdits();
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Rotate / Flip / Text / Export actions
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _rotationQuarter++);
                              _applyLocalEdits();
                            },
                            icon: const Icon(Icons.rotate_right_rounded, size: 18),
                            label: const Text('Rotate'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() => _flipH = !_flipH);
                              _applyLocalEdits();
                            },
                            icon: const Icon(Icons.flip_rounded, size: 18),
                            label: const Text('Flip'),
                          ),
                          OutlinedButton.icon(
                            onPressed: _addTextOverlayDialog,
                            icon: const Icon(Icons.title_rounded, size: 18),
                            label: const Text('Text'),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => _saveAndShare(share: false),
                            icon: const Icon(Icons.save_alt_rounded, size: 18),
                            label: const Text('Save'),
                          ),
                          FilledButton.icon(
                            onPressed: () => _saveAndShare(share: true),
                            icon: const Icon(Icons.share_rounded, size: 18),
                            label: const Text('Share'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Dharmik Stickers
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            const Text(
                              'धार्मिक स्टिकर: ',
                              style: TextStyle(fontSize: 12.5),
                            ),
                            ..._dharmikStickers.map((emoji) {
                              return ActionChip(
                                label: Text(emoji,
                                    style: const TextStyle(fontSize: 18)),
                                onPressed: () {
                                  setState(() {
                                    _overlays.add(
                                      _OverlayItem(
                                        text: emoji,
                                        position: const Offset(110, 90),
                                        color: Colors.white,
                                        fontSize: 38,
                                      ),
                                    );
                                  });
                                },
                              );
                            }),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      _sliderRow(
                        'Brightness',
                        _brightness,
                        0.5,
                        1.6,
                        (v) => setState(() => _brightness = v),
                        (_) => _applyLocalEdits(),
                      ),
                      _sliderRow(
                        'Contrast',
                        _contrast,
                        0.5,
                        1.6,
                        (v) => setState(() => _contrast = v),
                        (_) => _applyLocalEdits(),
                      ),
                      _sliderRow(
                        'Saturation',
                        _saturation,
                        0.0,
                        2.0,
                        (v) => setState(() => _saturation = v),
                        (_) => _applyLocalEdits(),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _sliderRow(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
    ValueChanged<double> onChangeEnd,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 82,
          child: Text(label, style: const TextStyle(fontSize: 12)),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyStudio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.auto_fix_high_rounded,
              size: 64,
              color: AppConstants.saffronGold,
            ),
            const SizedBox(height: 14),
            const Text(
              'Sharad AI फोटो स्टूडियो',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'कैमरा या गैलरी से फोटो चुनें — फिल्टर, रोटेट, धार्मिक स्टिकर (ॐ, तिलक, दीपक), टेक्स्ट और Gemini AI Magic Edit करें।',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
