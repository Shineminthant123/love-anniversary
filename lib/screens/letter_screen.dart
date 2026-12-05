import 'package:flutter/material.dart';
import '../config/love_config.dart';
import '../services/love_storage.dart';
import '../theme/love_theme.dart';

class LetterScreen extends StatefulWidget {
  final LoveState state;

  const LetterScreen({super.key, required this.state});

  @override
  State<LetterScreen> createState() => _LetterScreenState();
}

class _LetterScreenState extends State<LetterScreen> {
  bool _isOpened = false;
  int _section = 0; // 0: Love Letter, 1: Open When Envelopes

  Future<void> _editTextSheet({
    required String title,
    required String initialText,
    required Future<void> Function(String) onSave,
  }) async {
    final controller = TextEditingController(text: initialText);
    final updated = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        final palette = widget.state.palette;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: palette.deepText,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: 'ခလေးလေးအတွက် ရေးချင်တဲ့ စကားလေးတွေ...',
                  filled: true,
                  fillColor: palette.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, controller.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: palette.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    'သိမ်းမယ် ❤️',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (updated != null && updated.trim().isNotEmpty) {
      await onSave(updated.trim());
    }
  }

  void _openEnvelopeDialog(OpenWhenLetter item) {
    final palette = widget.state.palette;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          '${item.emoji} ${item.title}',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.w800,
            color: palette.deepText,
          ),
        ),
        content: Text(
          item.body,
          style: TextStyle(
            fontSize: 15,
            height: 1.7,
            color: palette.deepText,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _editTextSheet(
                title: 'စာလေး ပြင်ရေးမယ် ✍️',
                initialText: item.body,
                onSave: (v) => widget.state.updateOpenWhenBody(item.id, v),
              );
            },
            child: Text('ပြင်ရေးမယ်', style: TextStyle(color: palette.primary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: palette.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('ပိတ်မယ် ❤️'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('စာလွှာလေး 💌'),
        actions: [
          if (_section == 0 && _isOpened)
            IconButton(
              tooltip: 'စာပြင်ရေးမယ်',
              onPressed: () => _editTextSheet(
                title: 'စာလွှာလေး ပြင်ရေးမယ် ✍️',
                initialText: widget.state.loveLetter,
                onSave: widget.state.updateLoveLetter,
              ),
              icon: const Icon(Icons.edit_note_rounded),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: SegmentedButton<int>(
              selected: {_section},
              onSelectionChanged: (v) => setState(() => _section = v.first),
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return palette.primary;
                  }
                  return Colors.white;
                }),
                foregroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return Colors.white;
                  }
                  return palette.deepText;
                }),
              ),
              segments: const [
                ButtonSegment(value: 0, label: Text('စာလွှာ 💌')),
                ButtonSegment(value: 1, label: Text('Open When ✉️')),
              ],
            ),
          ),
          Expanded(
            child: _section == 0
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 105),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 500),
                      child: _isOpened
                          ? _buildOpenedLetter(palette)
                          : _buildSealedEnvelope(palette),
                    ),
                  )
                : _buildOpenWhenList(palette),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenWhenList(LovePalette palette) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
      itemCount: widget.state.openWhenLetters.length,
      itemBuilder: (context, index) {
        final item = widget.state.openWhenLetters[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.softSurface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(item.emoji, style: const TextStyle(fontSize: 24)),
              ),
              title: Text(
                item.title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: palette.deepText,
                ),
              ),
              subtitle: Text(
                'နှိပ်ပြီး ဖွင့်ဖတ်ကြည့်ပါ 💌',
                style: TextStyle(
                  fontSize: 12.5,
                  color: palette.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              trailing: Icon(Icons.mail_outline_rounded, color: palette.primary),
              onTap: () => _openEnvelopeDialog(item),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSealedEnvelope(LovePalette palette) {
    return Center(
      key: const ValueKey('sealed'),
      child: GestureDetector(
        onTap: () => setState(() => _isOpened = true),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: palette.primary.withValues(alpha: 0.25),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: palette.primary.withValues(alpha: 0.16),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: palette.softSurface,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.mail_lock_rounded,
                  size: 46,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                '${widget.state.partnerTwo}အတွက် စာအိတ်လေး 💌',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: palette.deepText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'From: ${widget.state.partnerOne} ❤️',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                decoration: BoxDecoration(
                  color: palette.primary,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'နှိပ်ပြီး ဖွင့်ဖတ်ကြည့်ပါ ✨',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOpenedLetter(LovePalette palette) {
    return Container(
      key: const ValueKey('opened'),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: palette.primary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.1),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.favorite_rounded, color: palette.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    LoveConfig.letterTitle,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: palette.deepText,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'စာအိတ်ပြန်ပိတ်မယ်',
                  onPressed: () => setState(() => _isOpened = false),
                  icon: Icon(
                    Icons.mark_email_unread_outlined,
                    color: palette.primary,
                  ),
                ),
              ],
            ),
            Divider(color: palette.softSurface, height: 28, thickness: 1.5),
            Text(
              widget.state.loveLetter,
              style: TextStyle(
                fontSize: 15.5,
                height: 1.8,
                color: palette.deepText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
