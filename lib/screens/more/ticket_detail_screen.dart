import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/ticket_service.dart';
import '../../utils/helpers.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;
  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketService _ticketService = TicketService();
  final _replyController = TextEditingController();
  Map<String, dynamic>? _ticket;
  List<Map<String, dynamic>> _replies = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _error;

  String get _userId => context.read<AuthProvider>().userId ?? '';

  @override
  void initState() {
    super.initState();
    _fetchDetail();
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _fetchDetail() async {
    setState(() => _isLoading = true);
    _error = null;
    try {
      final response = await _ticketService.getTicketDetail(_userId, widget.ticketId);
      final data = response['data'] as Map<String, dynamic>? ?? response['ticket'] as Map<String, dynamic>? ?? response;
      final repliesRaw = (data['replies'] as List<dynamic>?) ??
          (data['messages'] as List<dynamic>?) ??
          (data['conversation'] as List<dynamic>?) ??
          [];
      if (mounted) {
        setState(() {
          _ticket = data;
          _replies = repliesRaw.cast<Map<String, dynamic>>();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _sendReply() async {
    final message = _replyController.text.trim();
    if (message.isEmpty) return;

    setState(() => _isSending = true);
    try {
      await _ticketService.replyTicket({
        'user_id': _userId,
        'ticket_id': widget.ticketId,
        'message': message,
      });
      _replyController.clear();
      await _fetchDetail();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  String _field(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      if (map.containsKey(key) && map[key] != null) {
        return map[key]!.toString();
      }
    }
    return '';
  }

  Color _statusColor(String status, ColorScheme cs) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'open':
        return cs.primary;
      case 'closed':
        return Colors.grey;
      case 'resolved':
        return Colors.green;
      default:
        return cs.onSurfaceVariant;
    }
  }

  IconData _statusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.hourglass_empty;
      case 'open':
        return Icons.email;
      case 'closed':
        return Icons.check_circle;
      case 'resolved':
        return Icons.done;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ticket Details')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: cs.error),
                        const SizedBox(height: 16),
                        Text('Failed to load ticket', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant), textAlign: TextAlign.center),
                        const SizedBox(height: 24),
                        FilledButton.icon(
                          onPressed: _fetchDetail,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          _buildTicketHeader(theme, cs),
                          const SizedBox(height: 16),
                          if (_replies.isNotEmpty) ...[
                            const Divider(),
                            const SizedBox(height: 8),
                            Text('Conversation', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ..._replies.map((r) => _buildReplyBubble(r, cs, theme)),
                          ],
                        ],
                      ),
                    ),
                    _buildReplyInput(cs, theme),
                  ],
                ),
    );
  }

  Widget _buildTicketHeader(ThemeData theme, ColorScheme cs) {
    if (_ticket == null) return const SizedBox.shrink();
    final subject = _field(_ticket!, ['subject', 'title', 'name']);
    final message = _field(_ticket!, ['message', 'description']);
    final status = _field(_ticket!, ['status', 'ticket_status']);
    final dateStr = _field(_ticket!, ['date', 'created_at']);
    final date = DateTime.tryParse(dateStr);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(subject, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor(status, cs).withAlpha(30),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_statusIcon(status), size: 16, color: _statusColor(status, cs)),
                      const SizedBox(width: 4),
                      Text(status, style: TextStyle(color: _statusColor(status, cs), fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            if (date != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.access_time, size: 14, color: cs.onSurfaceVariant),
                  const SizedBox(width: 4),
                  Text(timeAgo(date), style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant)),
                ],
              ),
            ],
            if (message.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(message, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyBubble(Map<String, dynamic> reply, ColorScheme cs, ThemeData theme) {
    final msg = _field(reply, ['message', 'text', 'body']);
    final sender = _field(reply, ['sender', 'type']);
    final dateStr = _field(reply, ['date', 'created_at']);
    final date = DateTime.tryParse(dateStr);
    final isAdmin = sender.toLowerCase() == 'admin';

    return Align(
      alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Column(
          crossAxisAlignment: isAdmin ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isAdmin ? cs.primaryContainer : cs.surfaceContainerHighest,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: isAdmin ? const Radius.circular(16) : Radius.zero,
                  bottomRight: isAdmin ? Radius.zero : const Radius.circular(16),
                ),
              ),
              child: Text(
                msg,
                style: TextStyle(color: isAdmin ? cs.onPrimaryContainer : cs.onSurface),
              ),
            ),
            if (date != null) ...[
              const SizedBox(height: 4),
              Text(timeAgo(date), style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant, fontSize: 11)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReplyInput(ColorScheme cs, ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        boxShadow: [
          BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 8, offset: const Offset(0, -2)),
        ],
      ),
      padding: EdgeInsets.only(left: 16, right: 8, top: 8, bottom: MediaQuery.of(context).padding.bottom + 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _replyController,
              decoration: const InputDecoration(
                hintText: 'Type a reply...',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                isDense: true,
              ),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _sendReply(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _isSending ? null : _sendReply,
            icon: _isSending
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
