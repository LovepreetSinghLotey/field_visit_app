import 'package:uuid/uuid.dart';

import '../../services/history.dart';
import 'previous.dart';

import 'package:latlong2/latlong.dart';

import '../visit_map.dart';

import "package:flutter/foundation.dart";
import "package:image_picker/image_picker.dart";
import "package:geolocator/geolocator.dart";

import "../../core/theme/theme.dart";

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/visit_service.dart';

class Editor extends StatefulWidget {
  const Editor(this.service, {super.key});
  final VisitService service;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  final form = GlobalKey<FormState>();
  String shop = '', note = '';
  bool saved = false, draftError = false;
  late final String draftId;
  late final ShopHistory history;
  late final TextEditingController shopField;
  bool removed = false;
  void keep({bool photoChanged = false}) {
    if (!mounted || saved) return;
    try {
      if (shop.isEmpty && note.isEmpty && outcome == null && photo == null) {
        if (widget.service.draft != null) widget.service.discardDraft();
      } else {
        widget.service.keepDraft(
          {
            'id': draftId,
            'shop': shop,
            'note': note,
            'outcome': outcome,
            'photo': photo != null,
            'lat': position?.latitude,
            'lng': position?.longitude,
            'removed': removed,
          },
          photo,
          photoChanged: photoChanged,
        );
      }
      draftError = false;
    } catch (_) {
      draftError = true;
    }
    setState(() {});
  }

  @override
  void dispose() {
    shopField.dispose();
    super.dispose();
  }

  Future<void> discard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard this draft?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      try {
        widget.service.discardDraft();
        saved = true;
        context.pop();
      } catch (_) {
        setState(() => draftError = true);
      }
    }
  }

  void submit() {
    if (saved || !form.currentState!.validate()) return;
    try {
      widget.service.save(
        shop,
        outcome!,
        note,
        photo: photo,
        draftId: draftId,
        latitude: position?.latitude,
        longitude: position?.longitude,
      );
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save on this phone. Check storage and try again.',
          ),
        ),
      );
      return;
    }
    saved = true;
    context.pop(true);
  }

  String? outcome;
  LatLng? position;
  Uint8List? photo;
  bool locating = false, camera = false;
  String status = 'Add location';
  @override
  void initState() {
    super.initState();
    final draft = widget.service.draft;
    draftId = draft?['id'] ?? const Uuid().v4();
    shop = draft?['shop'] ?? '';
    note = draft?['note'] ?? '';
    outcome = draft?['outcome'];
    removed = draft?['removed'] ?? false;
    if (draft?['photo'] == true) {
      try {
        photo = widget.service.files?.file('draft.jpg').readAsBytesSync();
      } catch (_) {
        draftError = true;
      }
    }
    shopField = TextEditingController(text: shop);
    history = ShopHistory(widget.service.store.search(''));
    if (draft?['lat'] != null) {
      position = LatLng(draft!['lat'], draft['lng']);
    } else if (!removed) {
      locate();
    }
  }

  Future<void> locate() async {
    setState(() => locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        final fix = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            timeLimit: Duration(seconds: 10),
          ),
        );
        position = LatLng(fix.latitude, fix.longitude);
        removed = false;
        keep();
      } else {
        status = 'Location denied · Retry';
      }
    } catch (_) {
      status = 'Location unavailable · Retry';
    }
    if (mounted) setState(() => locating = false);
  }

  Future<void> capture() async {
    setState(() => camera = true);
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.camera,
        maxWidth: 1440,
        imageQuality: 80,
        requestFullMetadata: false,
      );
      if (image != null) {
        photo = await image.readAsBytes();
        keep(photoChanged: true);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera unavailable. You can save without a photo.'),
          ),
        );
      }
    }
    if (mounted) setState(() => camera = false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Log visit'),
        actions: [
          if (widget.service.draft != null)
            IconButton(
              tooltip: 'Discard draft',
              onPressed: discard,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Form(
              key: form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (draftError)
                            Text(
                              'Draft could not be saved. Check storage.',
                              style: TextStyle(color: colors.error),
                            ),
                          const Text('Shop name', style: labelStyle),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: shopField,
                            decoration: const InputDecoration(
                              hintText: 'Enter shop name',
                              prefixIcon: Icon(Icons.storefront_outlined),
                            ),
                            textCapitalization: TextCapitalization.words,
                            onChanged: (v) {
                              shop = v;
                              keep();
                            },
                            validator: (v) =>
                                v!.trim().isEmpty ? 'Enter a shop name' : null,
                          ),
                          Previous(history, shop, position, (value) {
                            shopField.text = value;
                            shop = value;
                            FocusScope.of(context).unfocus();
                            keep();
                          }),
                          const SizedBox(height: 24),
                          const Text('Outcome', style: labelStyle),
                          const SizedBox(height: 10),
                          FormField<String>(
                            initialValue: outcome,
                            validator: (v) =>
                                v == null ? 'Choose an outcome' : null,
                            builder: (field) => LayoutBuilder(
                              builder: (_, bounds) {
                                final two =
                                    bounds.maxWidth >= 310 &&
                                    MediaQuery.textScalerOf(context).scale(16) <
                                        21;
                                return Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    for (final entry in {
                                      'Order placed':
                                          Icons.shopping_bag_outlined,
                                      'Follow up': Icons.event_repeat,
                                      'No order': Icons.remove_circle_outline,
                                      'Shop closed': Icons.lock_outline,
                                    }.entries)
                                      SizedBox(
                                        width: two
                                            ? (bounds.maxWidth - 10) / 2
                                            : bounds.maxWidth,
                                        child: Semantics(
                                          selected: field.value == entry.key,
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              alignment: Alignment.centerLeft,
                                              minimumSize: const Size(0, 58),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                  ),
                                              foregroundColor:
                                                  field.value == entry.key
                                                  ? pine
                                                  : colors.onSurface,
                                              backgroundColor:
                                                  field.value == entry.key
                                                  ? lime
                                                  : colors
                                                        .surfaceContainerLowest,
                                              side: BorderSide(
                                                color: field.value == entry.key
                                                    ? pine
                                                    : colors.outlineVariant,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            onPressed: () {
                                              outcome = entry.key;
                                              field.didChange(outcome);
                                              keep();
                                              field.validate();
                                            },
                                            icon: Icon(entry.value, size: 20),
                                            label: Text(entry.key),
                                          ),
                                        ),
                                      ),
                                    if (field.hasError)
                                      Text(
                                        field.errorText!,
                                        style: TextStyle(color: colors.error),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text('Note (optional)', style: labelStyle),
                          const SizedBox(height: 10),
                          TextFormField(
                            initialValue: note,
                            decoration: const InputDecoration(
                              hintText: 'What happened at this visit?',
                            ),
                            textCapitalization: TextCapitalization.sentences,
                            minLines: 3,
                            maxLines: 8,
                            onChanged: (v) {
                              note = v;
                              keep();
                            },
                          ),
                          const SizedBox(height: 16),
                          if (photo != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.memory(
                                photo!,
                                height: 160,
                                fit: BoxFit.cover,
                              ),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 50),
                                  ),
                                  onPressed: camera ? null : capture,
                                  icon: const Icon(Icons.photo_camera_outlined),
                                  label: Text(
                                    photo == null
                                        ? 'Take shop photo'
                                        : 'Retake photo',
                                  ),
                                ),
                              ),
                              if (photo != null)
                                IconButton(
                                  tooltip: 'Remove photo',
                                  onPressed: () {
                                    photo = null;
                                    keep(photoChanged: true);
                                  },
                                  icon: const Icon(Icons.delete_outline),
                                ),
                            ],
                          ),
                          if (position != null) ...[
                            const SizedBox(height: 16),
                            VisitMap(
                              position!.latitude,
                              position!.longitude,
                              onPick: (point) => setState(() {
                                position = point;
                                keep();
                              }),
                            ),
                          ],
                          TextButton.icon(
                            onPressed: locating
                                ? null
                                : position == null
                                ? locate
                                : () => setState(() {
                                    position = null;
                                    removed = true;
                                    keep();
                                    status = 'Add location';
                                  }),
                            icon: Icon(
                              position == null
                                  ? Icons.my_location_outlined
                                  : Icons.location_on_outlined,
                            ),
                            label: Text(
                              locating
                                  ? 'Finding location…'
                                  : position == null
                                  ? status
                                  : 'Location attached · Remove',
                            ),
                          ),
                          if (locating)
                            const Text(
                              'Save now to continue without location.',
                              textAlign: TextAlign.center,
                            ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                    child: FilledButton.icon(
                      onPressed: camera ? null : submit,
                      icon: const Icon(Icons.check),
                      label: const Text('Save visit'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
