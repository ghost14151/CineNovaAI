import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() => runApp(const CineNovaApp());

class CineNovaApp extends StatelessWidget {
  const CineNovaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineNova AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF090B14),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8B5CF6),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const StudioPage(),
    );
  }
}

class StudioPage extends StatefulWidget {
  const StudioPage({super.key});

  @override
  State<StudioPage> createState() => _StudioPageState();
}

class _StudioPageState extends State<StudioPage> {
  final _scriptController = TextEditingController();
  String _style = 'Realistic';
  List<String> _scenes = [];

  final _characterNameController = TextEditingController(text: 'Aarav');
  final _characterLookController = TextEditingController(
    text: 'A young Indian boy in casual adventure clothes, friendly expression',
  );
  final _robotLookController = TextEditingController(
    text: 'A small friendly futuristic silver robot with blue glowing eyes',
  );
  List<String> _visualPrompts = [];
  bool _isGeneratingAi = false;

  Future<void> _generateWithAi() async {
    final input = _scriptController.text.trim();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle apni story ya idea paste karo.')),
      );
      return;
    }

    setState(() => _isGeneratingAi = true);
    try {
      final response = await http
          .post(
            Uri.parse('https://bitter-rain-f7ec.ghost14151611.workers.dev/'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'prompt': 'Turn this script or idea into a clear, engaging short film story with 3 to 5 scenes and natural dialogue. Return only the story, with each scene clearly labeled.\\n\\n$input',
            }),
          )
          .timeout(const Duration(seconds: 60));

      if (response.statusCode != 200) {
        throw Exception('AI server error: HTTP ${response.statusCode}. Please try again.');
      }

      final data = jsonDecode(response.body);
      String generatedText = '';
      if (data is Map<String, dynamic>) {
        final candidates = data['candidates'];
        if (candidates is List && candidates.isNotEmpty) {
          final content = candidates.first is Map ? candidates.first['content'] : null;
          final parts = content is Map ? content['parts'] : null;
          if (parts is List) {
            generatedText = parts
                .whereType<Map>()
                .map((part) => part['text']?.toString() ?? '')
                .where((part) => part.isNotEmpty)
                .join('\\n');
          }
        }
        generatedText = generatedText.isNotEmpty
            ? generatedText
            : (data['text'] ?? data['result'] ?? '').toString();
      }

      if (generatedText.trim().isEmpty) {
        throw Exception('AI response mein story text nahi mila.');
      }
      if (!mounted) return;
      setState(() {
        _scriptController.text = generatedText.trim();
        _scenes = [];
        _visualPrompts = [];
      });
      _createStoryboard();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('AI story ready!')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('AI generation failed: $error')),
      );
    } finally {
      if (mounted) setState(() => _isGeneratingAi = false);
    }
  }

  void _createVisualPrompts() {
    if (_scenes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle storyboard banao.')),
      );
      return;
    }
    final boy = _characterNameController.text.trim().isEmpty
        ? 'Main character'
        : _characterNameController.text.trim();
    final boyLook = _characterLookController.text.trim();
    final robotLook = _robotLookController.text.trim();
    setState(() {
      _visualPrompts = _scenes.asMap().entries.map((entry) {
        final styleText = switch (_style) {
          'Realistic' =>
            'PHOTOREALISTIC LIVE-ACTION FILM FRAME, realistic human proportions, natural textures, cinematic natural lighting, detailed real-world environment. Do not use cartoon or animation style.',
          'Cartoon / 3D' =>
            'STYLIZED 3D ANIMATED CARTOON FILM FRAME, clearly animated 3D characters, appealing rounded shapes, expressive cartoon faces, vibrant colors, polished family-animation look. Do not use photorealism or live-action style.',
          _ => 'STYLIZED 3D ANIMATED CARTOON FILM FRAME, expressive animated characters, vibrant colors.',
        };
        return '$styleText Selected visual style: $_style. Keep character designs consistent: $boy is $boyLook. The robot is $robotLook. Scene ${entry.key + 1}: ${entry.value}. Wide cinematic composition, no text, no watermark.';
      }).toList();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${_visualPrompts.length} visual prompts ready.')),
    );
  }

  void _createStoryboard() {
    final script = _scriptController.text.trim();
    if (script.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pehle apni story ya script paste karo.')),
      );
      return;
    }
    final parts = script
        .split(RegExp(r'(?<=[.!?])\s+|\n+'))
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    setState(() => _scenes = parts);
  }

  @override
  void dispose() {
    _scriptController.dispose();
    _characterNameController.dispose();
    _characterLookController.dispose();
    _robotLookController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.movie_creation_outlined, color: Color(0xFFA78BFA)),
            SizedBox(width: 10),
            Text('CineNova AI', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: const [Padding(
          padding: EdgeInsets.only(right: 16),
          child: Icon(Icons.auto_awesome, color: Color(0xFFFBBF24)),
        )],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [Color(0xFF30205D), Color(0xFF151A35)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('YOUR STORY, YOUR MOVIE',
                    style: TextStyle(color: Color(0xFFC4B5FD), letterSpacing: 1.4, fontSize: 11)),
                SizedBox(height: 10),
                Text('Imagine it.\nCreate it.',
                    style: TextStyle(fontSize: 32, height: 1.12, fontWeight: FontWeight.w800)),
                SizedBox(height: 10),
                Text('Paste a script and turn it into a scene-by-scene video plan.'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('1. Add your script',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _scriptController,
            minLines: 6,
            maxLines: 10,
            decoration: InputDecoration(
              hintText: 'Yahan apni kahani ya dialogues paste karo...',
              filled: true,
              fillColor: const Color(0xFF151827),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFF30364D)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _isGeneratingAi ? null : _generateWithAi,
              icon: _isGeneratingAi
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(_isGeneratingAi ? 'Generating with AI...' : 'Generate story with AI'),
            ),
          ),
          const SizedBox(height: 22),
          const Text('2. Choose video style',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _styleChoice('Realistic', Icons.camera_alt_outlined)),
              const SizedBox(width: 10),
              Expanded(child: _styleChoice('Cartoon / 3D', Icons.animation_outlined)),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _createStoryboard,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Create storyboard', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),

          if (_scenes.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text('3. Character design', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: _characterNameController,
              decoration: const InputDecoration(labelText: 'Main character name', filled: true),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _characterLookController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Main character appearance', filled: true),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _robotLookController,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Robot appearance', filled: true),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 52,
              child: OutlinedButton.icon(
                onPressed: _createVisualPrompts,
                icon: const Icon(Icons.image_search_outlined),
                label: const Text('Create scene visual prompts'),
              ),
            ),
            const SizedBox(height: 28),
            Text('Your storyboard • ${_scenes.length} ${_scenes.length == 1 ? 'scene' : 'scenes'}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ..._scenes.asMap().entries.map((entry) => Card(
              color: const Color(0xFF151827),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF39266D),
                  child: Text('${entry.key + 1}'),
                ),
                title: Text('Scene ${entry.key + 1}'),
                subtitle: Text(entry.value),
              ),
            )),
            const SizedBox(height: 8),

            if (_visualPrompts.isNotEmpty) ...[
              const SizedBox(height: 22),
              const Text('Scene visual prompts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ..._visualPrompts.asMap().entries.map((entry) => Card(
                color: const Color(0xFF1B2033),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Scene ${entry.key + 1} visual prompt', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFC4B5FD))),
                    const SizedBox(height: 8),
                    Text(entry.value),
                  ]),
                ),
              )),
              const SizedBox(height: 8),
              const Text('These are prepared prompts, not generated images. Connect an image-generation API to create actual visuals.', style: TextStyle(color: Colors.amberAccent, fontSize: 12)),
            ],
            const Text(
              'Starter preview: scenes are split on punctuation/new lines. AI visuals, character voices and video export will be connected in upcoming stages.',
              style: TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _styleChoice(String label, IconData icon) {
    final selected = _style == label;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => setState(() {
        _style = label;
        _visualPrompts = [];
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF30205D) : const Color(0xFF151827),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? const Color(0xFFA78BFA) : const Color(0xFF30364D)),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? const Color(0xFFC4B5FD) : Colors.white70),
            const SizedBox(height: 7),
            Text(label, textAlign: TextAlign.center,
                style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.normal)),
          ],
        ),
      ),
    );
  }
}
