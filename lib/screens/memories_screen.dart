import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/love_config.dart';
import '../services/love_storage.dart';
import '../services/photo_helper.dart';

class MemoriesScreen extends StatefulWidget {
  final LoveState state;

  const MemoriesScreen({super.key, required this.state});

  @override
  State<MemoriesScreen> createState() => _MemoriesScreenState();
}

class _MemoriesScreenState extends State<MemoriesScreen> {
  Future<void> _pickPhotoForMemory(String id) async {
    try {
      final path = await PhotoHelper.pickAndSaveImage(
        prefix: 'mem',
        maxWidth: 1200,
      );
      if (path != null) {
        await widget.state.updateMemoryPhoto(id, path);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ပုံရွေးချယ်ရာတွင် အဆင်မပြေပါ')),
      );
    }
  }

  void _openFullPhoto(String? path, String? url, String title) {
    final hasLocal = path != null && File(path).existsSync();
    final hasUrl = url != null && url.isNotEmpty;
    if (!hasLocal && !hasUrl) return;

    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(14),
        child: Stack(
          children: [
            InteractiveViewer(
              child: hasLocal
                  ? Image.file(File(path), fit: BoxFit.contain)
                  : Image.network(url!, fit: BoxFit.contain),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.pop(ctx),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            Positioned(
              left: 14,
              bottom: 12,
              right: 14,
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddMemoryDialog() async {
    final titleCtrl = TextEditingController();
    final storyCtrl = TextEditingController();
    DateTime pickedDate = DateTime.now();
    String selectedEmoji = '📸';
    String? savedImagePath;

    const emojis = ['📸', '🌸', '☕', '🧋', '🎬', '💍', '✈️', '🎂', '🌈'];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final palette = widget.state.palette;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'အမှတ်တရအသစ် ထည့်မယ် 📸',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: palette.deepText,
                      ),
                    ),
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: () async {
                        try {
                          final savedPath = await PhotoHelper.pickAndSaveImage(
                            prefix: 'mem',
                            maxWidth: 1200,
                          );
                          if (savedPath == null) return;
                          setModalState(() => savedImagePath = savedPath);
                        } catch (_) {
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('ပုံရွေးချယ်ရာတွင် အဆင်မပြေပါ'),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: savedImagePath != null ? 170 : 88,
                        decoration: BoxDecoration(
                          color: palette.background,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: palette.primary.withValues(alpha: 0.25),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: savedImagePath != null
                            ? Image.file(
                                File(savedImagePath!),
                                fit: BoxFit.cover,
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add_photo_alternate_rounded,
                                    color: palette.primary,
                                    size: 30,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Gallery ထဲက ဓာတ်ပုံရွေးမယ် (Optional)',
                                    style: TextStyle(
                                      color: palette.deepText
                                          .withValues(alpha: 0.75),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: emojis.map((e) {
                          final selected = e == selectedEmoji;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(e, style: const TextStyle(fontSize: 18)),
                              selected: selected,
                              selectedColor: palette.softSurface,
                              onSelected: (_) =>
                                  setModalState(() => selectedEmoji = e),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        labelText: 'ခေါင်းစဉ် (ဥပမာ - Hotpot Date)',
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading:
                          Icon(Icons.calendar_month, color: palette.primary),
                      title: Text(
                        'နေ့စွဲ: ${DateFormat('dd MMM yyyy').format(pickedDate)}',
                      ),
                      trailing: TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: pickedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (d != null) {
                            setModalState(() => pickedDate = d);
                          }
                        },
                        child: const Text('ရွေးမယ်'),
                      ),
                    ),
                    TextField(
                      controller: storyCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'အမှတ်တရ စာတိုလေး',
                        filled: true,
                        fillColor: palette.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: () async {
                          final rawTitle = titleCtrl.text.trim();
                          if (rawTitle.isEmpty && savedImagePath == null) {
                            return;
                          }
                          final item = MemoryItem(
                            id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
                            title: rawTitle.isEmpty
                                ? 'အမှတ်တရ ဓာတ်ပုံလေး 📸'
                                : rawTitle,
                            dateText:
                                DateFormat('dd MMM yyyy').format(pickedDate),
                            story: storyCtrl.text.trim().isEmpty
                                ? 'ပါးပါးနဲ့ ခလေးလေးရဲ့ အမှတ်တရလေး 💕'
                                : storyCtrl.text.trim(),
                            emoji: selectedEmoji,
                            imagePath: savedImagePath,
                          );
                          await widget.state.addMemory(item);
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text(
                          'သိမ်းဆည်းမယ် ❤️',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;
    final memories = widget.state.memories;

    return Scaffold(
      appBar: AppBar(
        title: const Text('အမှတ်တရများ 📸'),
        actions: [
          IconButton(
            tooltip: 'အမှတ်တရအသစ် ထည့်မယ်',
            onPressed: _showAddMemoryDialog,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
        itemCount: memories.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: OutlinedButton.icon(
                onPressed: _showAddMemoryDialog,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.primary,
                  side: BorderSide(color: palette.primary.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(Icons.add_photo_alternate_rounded),
                label: const Text(
                  'ဓာတ်ပုံနဲ့ အမှတ်တရအသစ် ထည့်မယ် ✨',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            );
          }

          final m = memories[index - 1];
          final hasLocal =
              m.imagePath != null && File(m.imagePath!).existsSync();
          final hasUrl = m.imageUrl != null && m.imageUrl!.isNotEmpty;
          final hasImage = hasLocal || hasUrl;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasImage) ...[
                      GestureDetector(
                        onTap: () =>
                            _openFullPhoto(m.imagePath, m.imageUrl, m.title),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: hasLocal
                              ? Image.file(
                                  File(m.imagePath!),
                                  width: double.infinity,
                                  height: 210,
                                  fit: BoxFit.cover,
                                )
                              : Image.network(
                                  m.imageUrl!,
                                  width: double.infinity,
                                  height: 210,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const SizedBox(
                                    height: 120,
                                    child: Center(
                                      child: Icon(Icons.broken_image_outlined),
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.softSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            m.emoji,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: palette.deepText,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                m.dateText,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: palette.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: hasImage ? 'ပုံပြောင်းတင်မယ်' : 'ဓာတ်ပုံထည့်မယ်',
                          onPressed: () => _pickPhotoForMemory(m.id),
                          icon: Icon(
                            Icons.add_a_photo_outlined,
                            size: 20,
                            color: palette.primary,
                          ),
                        ),
                        IconButton(
                          onPressed: () => widget.state.deleteMemory(m.id),
                          icon: Icon(
                            Icons.delete_outline_rounded,
                            size: 20,
                            color: palette.deepText.withValues(alpha: 0.4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      m.story,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.6,
                        color: palette.deepText.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
