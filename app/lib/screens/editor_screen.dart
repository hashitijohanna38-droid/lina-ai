import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  Uint8List? _imageBytes;
  String? _fileName;
  double _brightness = 1;
  double _contrast = 1;
  double _rotation = 0;
  String _prompt = '';

  Future<void> _pickFromGallery() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null) return;
    await _loadFile(file);
  }

  Future<void> _takePhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.camera);
    if (file == null) return;
    await _loadFile(file);
  }

  Future<void> _pickForWeb() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;

    setState(() {
      _imageBytes = result.files.single.bytes;
      _fileName = result.files.single.name;
    });
  }

  Future<void> _loadFile(XFile file) async {
    setState(() {
      _fileName = file.name;
    });
    _imageBytes = await file.readAsBytes();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lina AI'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.download_rounded)),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 900;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (wide)
                SizedBox(
                  width: 220,
                  child: _toolsPanel(),
                ),
              Expanded(child: _canvas()),
            ],
          );
        }),
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 900
          ? NavigationBar(
              destinations: const [
                NavigationDestination(icon: Icon(Icons.photo), label: 'Photo'),
                NavigationDestination(icon: Icon(Icons.auto_awesome), label: 'AI'),
                NavigationDestination(icon: Icon(Icons.text_fields), label: 'Text'),
              ],
            )
          : null,
    );
  }

  Widget _canvas() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3F1F7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE1DDE8)),
            ),
            clipBehavior: Clip.antiAlias,
            child: _imageBytes == null
                ? _uploadEmptyState()
                : Transform.rotate(
                    angle: _rotation,
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(_filterMatrix()),
                      child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _uploadEmptyState() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.add_photo_alternate_rounded, size: 48),
        const SizedBox(height: 12),
        const Text('Choose a photo'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: kIsWeb ? _pickForWeb : _pickFromGallery,
              icon: const Icon(Icons.photo_library),
              label: const Text('Gallery'),
            ),
            if (!kIsWeb)
              OutlinedButton.icon(
                onPressed: _takePhoto,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
          ],
        ),
      ],
    );
  }

  Widget _toolsPanel() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Adjustments', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _slider('Brightness', _brightness, 0.2, 2, (value) {
          setState(() => _brightness = value);
        }),
        _slider('Contrast', _contrast, 0.2, 2, (value) {
          setState(() => _contrast = value);
        }),
        _slider('Rotation', _rotation, -0.5, 0.5, (value) {
          setState(() => _rotation = value);
        }),
        const Divider(height: 32),
        const Text('AI edit', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          onChanged: (value) => _prompt = value,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Make the background bright...',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: _prompt.isEmpty ? null : () {},
          icon: const Icon(Icons.auto_awesome),
          label: const Text('Apply'),
        ),
      ],
    );
  }

  Widget _slider(String label, double value, double min, double max,
      ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Slider(value: value, min: min, max: max, onChanged: onChanged),
      ],
    );
  }

  List<double> _filterMatrix() {
    final c = _contrast;
    final b = (_brightness - 1) * 255;
    final offset = 128 * (1 - c) + b;
    return <double>[
      c, 0, 0, 0, offset,
      0, c, 0, 0, offset,
      0, 0, c, 0, offset,
      0, 0, 0, 1, 0,
    ];
  }
}
