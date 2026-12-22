import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/item.dart';
import '../services/report_service.dart';
import '../services/auth_service.dart';
import '../services/input_validation.dart';
import '../widgets/verification_panel.dart';
import '../services/photo_codec.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ReportItemScreen extends StatefulWidget {
  final bool isLost;
  final Item? existing;
  const ReportItemScreen({super.key, required this.isLost, this.existing});
  @override
  State<ReportItemScreen> createState() => _ReportItemScreenState();
}
class _ReportItemScreenState extends State<ReportItemScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _description = TextEditingController(),
      _location = TextEditingController(), _date = TextEditingController(), _contact = TextEditingController();
  String? _category, _error;
  Uint8List? _photo;
  bool _busy = false, _preparingPhoto = false, _slowSave = false, _leaving = false;
  Timer? _saveTimer;
  @override
  void initState() {
    super.initState();
    final item = widget.existing;
    if (item != null) {
      _name.text = item.title; _description.text = item.description;
      _location.text = item.location; _date.text = item.date; _contact.text = item.contact;
      _category = itemCategories.contains(item.category) ? item.category : 'Other';
    }
  }
  @override
  void dispose() {
    _saveTimer?.cancel();
    for (final c in [_name, _description, _location, _date, _contact]) { c.dispose(); }
    super.dispose();
  }
  String? _required(String? value, String label, int limit) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter $label';
    if (v.length > limit) return 'Use at most $limit characters';
    return null;
  }
  Future<void> _pickDate() async {
    final date = await showDatePicker(context: context, initialDate: DateTime.now(),
      firstDate: DateTime(2020), lastDate: DateTime.now());
    if (date != null && mounted) _date.text = formatDate(date);
  }
  Future<void> _pickPhoto() async {
    if (_busy || _preparingPhoto) return;
    setState(() { _preparingPhoto = true; _error = null; });
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 1600, maxHeight: 1600, imageQuality: 90);
      if (image == null || !mounted) return;
      if (await image.length() > maxSourcePhotoBytes) {
        throw const FormatException('Choose a JPG, PNG or WebP image under 10 MB.');
      }
      final bytes = await image.readAsBytes();
      final compressed = compressReportPhoto(bytes);
      if (mounted) setState(() { _photo = compressed; _error = null; });
    } on FormatException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Unable to prepare this photo. Try another JPG, PNG or WebP.');
    } finally {
      if (mounted) setState(() => _preparingPhoto = false);
    }
  }
  Future<void> _submit() async {
    if (_busy || _preparingPhoto || !_form.currentState!.validate()) return;
    if (widget.existing == null && AuthService.instance.currentUser?.emailVerified != true) {
      await showVerification(context);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() { _busy = true; _error = null; _slowSave = false; });
    _saveTimer = Timer(const Duration(seconds: 20), () {
      if (mounted && _busy) setState(() => _slowSave = true);
    });
    try {
      await ReportService.instance.save(existing: widget.existing,
        type: widget.isLost ? ItemType.lost : ItemType.found,
        title: _name.text, description: _description.text, category: _category!,
        location: _location.text, date: _date.text, contact: _contact.text == widget.existing?.contact ? _contact.text : InputValidation.normalizedContact(_contact.text),
        photo: _photo);
      if (!mounted || _leaving) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.existing == null ? 'Report saved to Firebase.' : 'Report updated.')));
      setState(() => _busy = false);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) setState(() => _error = ReportService.message(e));
    } finally {
      _saveTimer?.cancel();
      if (mounted) setState(() { _busy = false; _slowSave = false; });
    }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final type = widget.isLost ? 'Lost' : 'Found';
    final editing = widget.existing != null;
    return PopScope(canPop: !_busy && !_preparingPhoto, child: Scaffold(
      appBar: blueAppBar(editing ? 'Edit report' : 'Report $type Item'),
      body: ContentWidth(child: SingleChildScrollView(padding: const EdgeInsets.all(22),
        child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ScreenTitle(editing ? 'Update your $type item' : 'Tell us what you ${type.toLowerCase()}'),
          const SmallText('Please include the key details that will help another student identify the item.'),
          const SizedBox(height: 16),
          if (!editing) ...[
            InkWell(onTap: _busy || _preparingPhoto ? null : _pickPhoto, borderRadius: BorderRadius.circular(15),
              child: Container(width: double.infinity, height: 140,
                decoration: BoxDecoration(color: p.uploadBg, border: Border.all(color: p.uploadBorder), borderRadius: BorderRadius.circular(15)),
                child: _photo != null ? ClipRRect(borderRadius: BorderRadius.circular(15), child: Image.memory(_photo!, fit: BoxFit.contain))
                  : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 36, color: p.accent),
                    const SizedBox(height: 8), Text('Add item photo (optional)', style: TextStyle(color: p.accent)),
                    const SmallText('JPG, PNG or WebP • up to 10 MB before compression'),
                  ]),
              )),
            if (_preparingPhoto) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: LinearProgressIndicator()),
            if (_photo != null) TextButton.icon(onPressed: _busy || _preparingPhoto ? null : () => setState(() => _photo = null),
              icon: const Icon(Icons.close), label: const Text('Remove photo')),
            const SizedBox(height: 16),
          ],
          AppField(label: 'ITEM NAME', hint: 'e.g. Black wallet', controller: _name, enabled: !_busy,
            validator: (v) => _required(v, 'the item name', 100)),
          AppField(label: 'DESCRIPTION', hint: 'Colour, brand, identifying features', controller: _description, enabled: !_busy, maxLines: 3,
            validator: InputValidation.description),
          Text('CATEGORY', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: p.label)),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(initialValue: _category, isExpanded: true,
            hint: const Text('Select category'),
            items: itemCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: _busy ? null : (v) => setState(() => _category = v),
            validator: (v) => v == null ? 'Select a category' : null),
          const SizedBox(height: 14),
          AppField(label: 'LOCATION', hint: 'e.g. Central Library', icon: Icons.place_outlined, controller: _location, enabled: !_busy,
            validator: (v) => _required(v, 'the location', 150)),
          AppField(label: 'DATE ${type.toUpperCase()}', hint: 'Select a date', icon: Icons.calendar_today_outlined, controller: _date, enabled: !_busy,
            readOnly: true, onTap: _busy ? null : _pickDate, validator: (v) => _required(v, 'the date', 40)),
          AppField(label: 'CONTACT (OPTIONAL)', hint: '03XXXXXXXXX or email', controller: _contact, enabled: !_busy,
            // Retain an existing legacy contact when unchanged.
            validator: (v) => editing && v == widget.existing?.contact ? null : InputValidation.contact(v)),
          const SmallText('Contact details and any photo you choose will be visible to authenticated users. Do not enter sensitive information.'),
          const SizedBox(height: 18),
          if (_error != null) ...[Text(_error!, style: TextStyle(color: p.danger)), const SizedBox(height: 12)],
          if (_busy) ...[
            const LinearProgressIndicator(), const SizedBox(height: 12),
            if (_slowSave) ...[
              const SmallText('Still waiting for Firebase. Check your internet connection. Your report may be queued and could save after reconnection.'),
              TextButton(onPressed: () { _leaving = true; Navigator.pop(context); },
                child: const Text('Leave (save may still complete)')),
            ],
          ],
          AppButton(label: _busy ? 'Saving report…' : editing ? 'Save changes' : 'Submit report',
            icon: Icons.check, onPressed: _busy || _preparingPhoto ? null : _submit),
        ])),
      )),
    ));
  }
}
