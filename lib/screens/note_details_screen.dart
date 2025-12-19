import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../model/note.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/notes_provider.dart';

class NoteDetailsScreen extends ConsumerStatefulWidget {
  final Note note;

  const NoteDetailsScreen({super.key, required this.note});

  @override
  ConsumerState<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends ConsumerState<NoteDetailsScreen> {
  double? _distanceToNote;
  bool _isCalculatingDistance = false;

  @override
  void initState() {
    super.initState();
    _calculateDistance();
  }

  Future<void> _calculateDistance() async {
    setState(() {
      _isCalculatingDistance = true;
    });

    try {
      final locationService = ref.read(locationServiceProvider);
      final hasPermission = await locationService.hasLocationPermission();

      if (hasPermission) {
        final position = await locationService.getCurrentLocation();
        if (position != null) {
          final distance = locationService.calculateDistance(
            position.latitude,
            position.longitude,
            widget.note.latitude,
            widget.note.longitude,
          );
          setState(() {
            _distanceToNote = distance;
            _isCalculatingDistance = false;
          });
        } else {
          setState(() {
            _isCalculatingDistance = false;
          });
        }
      } else {
        setState(() {
          _isCalculatingDistance = false;
        });
      }
    } catch (e) {
      setState(() {
        _isCalculatingDistance = false;
      });
    }
  }

  Future<void> _openInGoogleMaps() async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${widget.note.latitude},${widget.note.longitude}',
    );

    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open Google Maps'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteNote() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(notesProvider.notifier).deleteNote(widget.note.id);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Note deleted'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Details'),
        elevation: 2,
        actions: [
          IconButton(icon: const Icon(Icons.delete), onPressed: _deleteNote),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              widget.note.title,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Date
            Text(
              _formatDate(widget.note.createdAt),
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            const Divider(height: 32),
            // Content
            Text(
              'Content',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              widget.note.content,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const Divider(height: 32),
            // Location Section
            Text(
              'Location',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLocationRow(
                      Icons.my_location,
                      'Latitude',
                      widget.note.latitude.toStringAsFixed(6),
                    ),
                    const SizedBox(height: 12),
                    _buildLocationRow(
                      Icons.explore,
                      'Longitude',
                      widget.note.longitude.toStringAsFixed(6),
                    ),
                    if (_distanceToNote != null) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      _buildLocationRow(
                        Icons.straighten,
                        'Distance',
                        '${_distanceToNote!.toStringAsFixed(2)} km away',
                      ),
                    ] else if (_isCalculatingDistance) ...[
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Calculating distance...',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Open in Maps Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _openInGoogleMaps,
                icon: const Icon(Icons.map),
                label: const Text('Open in Google Maps'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.blue[700]),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
        Expanded(
          child: Text(value, style: TextStyle(color: Colors.grey[700])),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
