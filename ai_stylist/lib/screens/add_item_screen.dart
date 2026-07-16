import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../services/image_analysis.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// 2b — Add item: live camera viewfinder, capture, then on-device analysis
/// (resize + dominant color) feeds the tag-review step.
class AddItemScreen extends StatefulWidget {
  const AddItemScreen({super.key});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  CameraController? _camera;
  String? _cameraError;
  bool _busy = false;

  // Review state, non-null once a photo is taken/picked.
  Uint8List? _photo;
  ImageAnalysis? _analysis;
  ItemCategory _category = ItemCategory.top;
  late final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'no camera found');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(back, ResolutionPreset.medium, enableAudio: false);
      await controller.initialize();
      if (!mounted) {
        controller.dispose();
        return;
      }
      setState(() => _camera = controller);
    } catch (e) {
      if (mounted) setState(() => _cameraError = 'camera unavailable');
    }
  }

  @override
  void dispose() {
    _camera?.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _capture() async {
    final cam = _camera;
    if (cam == null || _busy) return;
    setState(() => _busy = true);
    try {
      final shot = await cam.takePicture();
      await _analyze(await shot.readAsBytes());
    } catch (e) {
      if (mounted) showToast(context, 'Could not take the photo — try again');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (picked != null) await _analyze(await picked.readAsBytes());
    } catch (e) {
      if (mounted) showToast(context, 'Could not open the gallery');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _analyze(Uint8List bytes) async {
    final analysis = await analyzePhoto(bytes);
    if (!mounted) return;
    setState(() {
      _photo = bytes;
      _analysis = analysis;
      _nameController.text = '${analysis.colorName} ${_category.label}';
    });
  }

  void _retake() => setState(() {
        _photo = null;
        _analysis = null;
      });

  void _save() {
    final analysis = _analysis;
    if (analysis == null) return;
    final name = _nameController.text.trim().isEmpty
        ? '${analysis.colorName} ${_category.label}'
        : _nameController.text.trim();
    final state = context.read<AppState>();
    state.addItem(
      name: name,
      category: _category,
      tags: [_category.label, analysis.colorName],
      colorHex: analysis.colorHex,
      imageB64: analysis.resizedB64,
    );
    Navigator.of(context).pop();
    showToast(context, '$name added to closet');
  }

  @override
  Widget build(BuildContext context) {
    final reviewing = _photo != null;
    return Scaffold(
      backgroundColor: AppColors.cocoa,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.arrow_back, color: AppColors.cream),
                  ),
                  Text('Add item', style: AppText.heading(15, color: AppColors.cream)),
                  GestureDetector(
                    onTap: _pickFromGallery,
                    child: const Icon(Icons.photo_library_outlined,
                        color: AppColors.cream, size: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: reviewing ? _reviewPane() : _viewfinderPane(),
              ),
            ),
            _bottomSheetPane(reviewing),
          ],
        ),
      ),
    );
  }

  Widget _viewfinderPane() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (_camera != null)
            FittedBox(
              fit: BoxFit.cover,
              clipBehavior: Clip.hardEdge,
              child: SizedBox(
                width: _camera!.value.previewSize?.height ?? 300,
                height: _camera!.value.previewSize?.width ?? 400,
                child: CameraPreview(_camera!),
              ),
            )
          else
            Skeleton(
              label: _cameraError == null
                  ? 'starting camera…'
                  : '$_cameraError — use the gallery ↗',
              radius: 20,
              stripeA: AppColors.camBg,
              stripeB: AppColors.camStripe,
              labelColor: const Color(0x8CFBF4F1),
            ),
          Positioned(
            left: 40, right: 40, top: 44, bottom: 44,
            child: CustomPaint(
              painter: const DashedBorderPainter(radius: 16, color: AppColors.rose, strokeWidth: 2),
            ),
          ),
          Positioned(
            top: 24, left: 0, right: 0,
            child: Text('centre the piece in the frame',
                textAlign: TextAlign.center, style: AppText.mono(12, color: AppColors.rose)),
          ),
        ],
      ),
    );
  }

  Widget _reviewPane() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox.expand(
        child: Image.memory(_photo!, fit: BoxFit.cover),
      ),
    );
  }

  Widget _bottomSheetPane(bool reviewing) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      decoration: const BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: reviewing ? _reviewControls() : _captureControls(),
      ),
    );
  }

  Widget _captureControls() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('snap a piece — the stylist tags it for you',
            style: AppText.body(13, color: AppColors.cocoaFaded(.5))),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoundControl(Icons.photo_library_outlined, size: 52, onTap: _pickFromGallery),
            const SizedBox(width: 24),
            RoundControl(
              _busy ? Icons.hourglass_top : Icons.camera_alt,
              size: 76,
              filled: true,
              onTap: _camera == null ? null : _capture,
            ),
            const SizedBox(width: 24),
            const SizedBox(width: 52),
          ],
        ),
      ],
    );
  }

  Widget _reviewControls() {
    final analysis = _analysis!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in ItemCategory.values)
              StyleChip(c.label,
                  style: c == _category ? ChipStyle.filled : ChipStyle.outline,
                  onTap: () => setState(() {
                        _category = c;
                        _nameController.text = '${analysis.colorName} ${c.label}';
                      })),
            StyleChip(analysis.colorName, style: ChipStyle.accent),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _nameController,
          style: AppText.body(15, weight: FontWeight.w500),
          decoration: InputDecoration(
            isDense: true,
            labelText: 'name',
            labelStyle: AppText.mono(12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.cocoaFaded(.3), width: 1.5),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.cocoa, width: 2),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: BigButton('Retake', onTap: _retake)),
            const SizedBox(width: 10),
            Expanded(flex: 2, child: BigButton('Save to closet', primary: true, onTap: _save)),
          ],
        ),
      ],
    );
  }
}
