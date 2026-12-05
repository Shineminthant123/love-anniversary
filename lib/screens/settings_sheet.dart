import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/love_storage.dart';
import '../services/photo_helper.dart';
import '../theme/love_theme.dart';

class SettingsSheet extends StatefulWidget {
  final LoveState state;

  const SettingsSheet({super.key, required this.state});

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  late final TextEditingController _p1Ctrl;
  late final TextEditingController _p2Ctrl;
  late final TextEditingController _pinCtrl;
  late final TextEditingController _roomCtrl;
  late final TextEditingController _urlCtrl;
  late final TextEditingController _keyCtrl;
  late DateTime _selectedDate;
  late bool _pinEnabled;
  late int _myRole;
  bool _connecting = false;

  @override
  void initState() {
    super.initState();
    _p1Ctrl = TextEditingController(text: widget.state.partnerOne);
    _p2Ctrl = TextEditingController(text: widget.state.partnerTwo);
    _pinCtrl = TextEditingController(text: widget.state.passcode);
    _roomCtrl = TextEditingController(text: widget.state.roomCode);
    _urlCtrl = TextEditingController(text: widget.state.supabaseUrl);
    _keyCtrl = TextEditingController(text: widget.state.supabaseAnonKey);
    _selectedDate = widget.state.anniversaryDate;
    _pinEnabled = widget.state.passcodeEnabled;
    _myRole = widget.state.myRole;
  }

  @override
  void dispose() {
    _p1Ctrl.dispose();
    _p2Ctrl.dispose();
    _pinCtrl.dispose();
    _roomCtrl.dispose();
    _urlCtrl.dispose();
    _keyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(int partnerNumber) async {
    try {
      final path = await PhotoHelper.pickAndSaveImage(
        prefix: 'avatar_$partnerNumber',
        maxWidth: 700,
      );
      if (path != null) {
        await widget.state.updatePartnerPhoto(
          partnerNumber: partnerNumber,
          path: path,
        );
        if (mounted) setState(() {});
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ပုံရွေးချယ်ရာတွင် အဆင်မပြေပါ')),
      );
    }
  }

  Widget _buildPhotoPickerCard({
    required int partnerNumber,
    required String label,
    required String emoji,
    required String? photoPath,
    required String? photoUrl,
    required LovePalette palette,
  }) {
    final hasLocal = photoPath != null && File(photoPath).existsSync();
    final hasRemote = photoUrl != null && photoUrl.isNotEmpty;
    final hasPhoto = hasLocal || hasRemote;

    ImageProvider? imageProvider;
    if (hasLocal) {
      imageProvider = FileImage(File(photoPath));
    } else if (hasRemote) {
      imageProvider = NetworkImage(photoUrl);
    }

    return Expanded(
      child: InkWell(
        onTap: () => _pickPhoto(partnerNumber),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: Colors.white,
                backgroundImage: imageProvider,
                child: hasPhoto
                    ? null
                    : Text(emoji, style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(height: 6),
              Text(
                '$label ပုံတင်မယ် 📷',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: palette.deepText,
                ),
              ),
              if (hasPhoto)
                TextButton(
                  onPressed: () async {
                    await widget.state.updatePartnerPhoto(
                      partnerNumber: partnerNumber,
                      path: null,
                    );
                    if (mounted) setState(() {});
                  },
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  child: const Text('ပုံဖျက်မယ်', style: TextStyle(fontSize: 11)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _connectSupabase() async {
    setState(() => _connecting = true);
    await widget.state.setMyRole(_myRole);
    final ok = await widget.state.connectOnline(
      url: _urlCtrl.text,
      anonKey: _keyCtrl.text,
      newRoomCode: _roomCtrl.text,
    );
    if (!mounted) return;
    setState(() => _connecting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Supabase Online Sync ချိတ်ဆက်ပြီးပါပြီ 🟢'
              : (widget.state.syncError ??
                  'Supabase URL နဲ့ Key ကို စစ်ဆေးပေးပါ'),
        ),
      ),
    );
  }

  Future<void> _save() async {
    await widget.state.setMyRole(_myRole);
    await widget.state.updateCoupleInfo(
      p1: _p1Ctrl.text,
      p2: _p2Ctrl.text,
      date: _selectedDate,
    );
    await widget.state.setPasscodeSettings(
      enabled: _pinEnabled,
      code: _pinCtrl.text.trim(),
    );
    if (_urlCtrl.text.trim().isNotEmpty && _keyCtrl.text.trim().isNotEmpty) {
      await widget.state.connectOnline(
        url: _urlCtrl.text,
        anonKey: _keyCtrl.text,
        newRoomCode: _roomCtrl.text,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = widget.state.palette;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App အချက်အလက် ပြင်ဆင်မယ် ⚙️',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: palette.deepText,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'ဒီဖုန်းကို ဘယ်သူသုံးနေတာလဲ?',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: palette.deepText,
              ),
            ),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              selected: {_myRole},
              onSelectionChanged: (v) => setState(() => _myRole = v.first),
              segments: [
                ButtonSegment(
                  value: 1,
                  label: Text('${widget.state.partnerOne} 🐻'),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('${widget.state.partnerTwo} 🐰'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _p1Ctrl,
                    decoration: InputDecoration(
                      labelText: 'နာမည် (၁)',
                      filled: true,
                      fillColor: palette.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _p2Ctrl,
                    decoration: InputDecoration(
                      labelText: 'နာမည် (၂)',
                      filled: true,
                      fillColor: palette.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildPhotoPickerCard(
                  partnerNumber: 1,
                  label: _p1Ctrl.text.trim().isEmpty
                      ? widget.state.partnerOne
                      : _p1Ctrl.text.trim(),
                  emoji: '🐻',
                  photoPath: widget.state.partnerOnePhotoPath,
                  photoUrl: widget.state.partnerOnePhotoUrl,
                  palette: palette,
                ),
                const SizedBox(width: 12),
                _buildPhotoPickerCard(
                  partnerNumber: 2,
                  label: _p2Ctrl.text.trim().isEmpty
                      ? widget.state.partnerTwo
                      : _p2Ctrl.text.trim(),
                  emoji: '🐰',
                  photoPath: widget.state.partnerTwoPhotoPath,
                  photoUrl: widget.state.partnerTwoPhotoUrl,
                  palette: palette,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.favorite, color: palette.primary),
              title: Text(
                'Anniversary: ${DateFormat('dd MMM yyyy').format(_selectedDate)}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: TextButton(
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(1990),
                    lastDate: DateTime.now(),
                  );
                  if (d != null) setState(() => _selectedDate = d);
                },
                child: const Text('နေ့စွဲရွေးမယ်'),
              ),
            ),
            const Divider(height: 24),
            Row(
              children: [
                Icon(
                  widget.state.isOnlineConnected
                      ? Icons.cloud_done_rounded
                      : Icons.cloud_queue_rounded,
                  color: widget.state.isOnlineConnected
                      ? Colors.green
                      : palette.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Supabase Online Sync ☁️',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: palette.deepText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _roomCtrl,
              decoration: InputDecoration(
                labelText: 'Couple Room Code (၂ လုံးတူတူထည့်ပါ)',
                filled: true,
                fillColor: palette.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _urlCtrl,
              decoration: InputDecoration(
                labelText: 'Supabase Project URL (https://xxx.supabase.co)',
                filled: true,
                fillColor: palette.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _keyCtrl,
              decoration: InputDecoration(
                labelText: 'Supabase Anon Public Key',
                filled: true,
                fillColor: palette.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _connecting ? null : _connectSupabase,
                icon: Icon(Icons.sync_rounded, color: palette.primary),
                label: Text(
                  _connecting ? 'ချိတ်ဆက်နေသည်...' : 'Online ချိတ်ဆက်စမ်းသပ်မယ် ☁️',
                  style: TextStyle(
                    color: palette.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const Divider(height: 24),
            Text(
              'Theme အရောင် 🎨',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: palette.deepText,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: LovePalette.values.map((p) {
                final selected = p == widget.state.palette;
                return ChoiceChip(
                  label: Text(p.label),
                  selected: selected,
                  selectedColor: p.softSurface,
                  avatar: CircleAvatar(backgroundColor: p.primary, radius: 8),
                  onSelected: (_) => widget.state.setPalette(p),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Passcode Lock ဖွင့်ထားမယ် 🔒'),
              subtitle: const Text('App ဖွင့်တိုင်း ဂဏန်း ၄ လုံး တောင်းပါမယ်'),
              value: _pinEnabled,
              activeColor: palette.primary,
              onChanged: (v) => setState(() => _pinEnabled = v),
            ),
            if (_pinEnabled)
              TextField(
                controller: _pinCtrl,
                maxLength: 4,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Passcode ဂဏန်း ၄ လုံး',
                  filled: true,
                  fillColor: palette.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: palette.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'သိမ်းမယ် ❤️',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
