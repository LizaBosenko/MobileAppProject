import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../generated/app_localizations.dart';
import '../models/todo_entity.dart';
import '../providers/todo_providers.dart';
import 'map_screen.dart';

class FormScreen extends ConsumerStatefulWidget {
  const FormScreen({super.key, this.todo});

  final TodoEntity? todo;

  @override
  ConsumerState<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends ConsumerState<FormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  DateTime? _dueDate;
  String? _filePath;
  bool _completed = false;
  double? _latitude;
  double? _longitude;

  @override
  void initState() {
    super.initState();
    final todo = widget.todo;
    if (todo != null) {
      _titleController.text = todo.title;
      _descriptionController.text = todo.description;
      _dueDate = todo.dueDate;
      _filePath = todo.attachmentPath;
      _completed = todo.completed;
      _latitude = todo.latitude;
      _longitude = todo.longitude;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => _dueDate = picked);
    }
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    final file = result?.files.single;
    if (file?.path != null) {
      setState(() => _filePath = file?.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final todo = TodoEntity(
      id: widget.todo?.id ?? 0,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      dueDate: _dueDate,
      completed: _completed,
      attachmentPath: _filePath,
      latitude: _latitude,
      longitude: _longitude,
    );

    final notifier = ref.read(todoListProvider.notifier);
    if (widget.todo == null) {
      await notifier.addTodo(todo);
    } else {
      await notifier.updateTodo(todo);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.todo != null;
    final hasLocation = _latitude != null && _longitude != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editTodo : l10n.addTodo),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: InputDecoration(labelText: l10n.titleLabel),
              validator: (value) =>
                  value == null || value.trim().isEmpty
                      ? l10n.requiredField
                      : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: l10n.descriptionLabel),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.dueDateLabel),
              subtitle: Text(
                _dueDate == null
                    ? l10n.pickDate
                    : MaterialLocalizations.of(context)
                        .formatFullDate(_dueDate!),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.date_range_outlined),
                onPressed: _pickDate,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _completed,
              title: Text(l10n.completed),
              onChanged: (value) => setState(() => _completed = value),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.locationLabel),
              subtitle: Text(
                hasLocation
                    ? '${_latitude!.toStringAsFixed(5)}, ${_longitude!.toStringAsFixed(5)}'
                    : l10n.noLocation,
              ),
              trailing: hasLocation
                  ? Icon(Icons.check_circle, color: Theme.of(context).colorScheme.primary)
                  : null,
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _useCurrentLocation,
                    icon: const Icon(Icons.my_location_outlined),
                    label: Text(l10n.useCurrentLocation),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _selectOnMap,
                    icon: const Icon(Icons.map_outlined),
                    label: Text(l10n.selectOnMap),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _pickFile,
              icon: const Icon(Icons.attach_file),
              label: Text(l10n.pickFile),
            ),
            if (_filePath != null) ...[
              const SizedBox(height: 8),
              Text('${l10n.selectedFile}: ${_filePath!}'),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _save,
                    child: Text(l10n.save),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _useCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _latitude = position.latitude;
      _longitude = position.longitude;
    });
  }

  Future<void> _selectOnMap() async {
    final initial = _latitude != null && _longitude != null
        ? LatLng(_latitude!, _longitude!)
        : null;
    final result = await context.pushNamed(
      'map',
      extra: MapScreenArgs(selectionMode: true, initialLocation: initial),
    );
    if (result is LatLng) {
      setState(() {
        _latitude = result.latitude;
        _longitude = result.longitude;
      });
    }
  }
}
