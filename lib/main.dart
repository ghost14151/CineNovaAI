import 'package:flutter/material.dart';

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
      onTap: () => setState(() => _style = label),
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
