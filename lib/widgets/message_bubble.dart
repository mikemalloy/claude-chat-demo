import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../models/message.dart';

class MessageBubble extends StatefulWidget {
  final Message message;
  
  const MessageBubble({
    Key? key,
    required this.message,
  }) : super(key: key);

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  bool _showTimestamp = false;

  void _copyToClipboard() {
    Clipboard.setData(ClipboardData(text: widget.message.content));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Message copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUser = widget.message.isUser;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _showTimestamp = !_showTimestamp;
        });
      },
      onLongPress: _copyToClipboard,
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          margin: EdgeInsets.only(
            left: isUser ? 48 : 8,
            right: isUser ? 8 : 48,
            top: 4,
            bottom: 4,
          ),
          child: Column(
            crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Material(
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                elevation: 1,
                color: isUser 
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceVariant,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: isUser
                      ? Text(
                          widget.message.content,
                          style: TextStyle(
                            color: theme.colorScheme.onPrimary,
                            fontSize: 15,
                          ),
                        )
                      : widget.message.content.startsWith('Error:')
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: theme.colorScheme.error,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    widget.message.content.substring(7),
                                    style: TextStyle(
                                      color: theme.colorScheme.error,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : MarkdownBody(
                              data: widget.message.content,
                              selectable: true,
                              styleSheet: MarkdownStyleSheet(
                                p: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 15,
                                ),
                                code: TextStyle(
                                  backgroundColor: theme.colorScheme.surface,
                                  color: theme.colorScheme.onSurface,
                                  fontFamily: 'monospace',
                                ),
                                codeblockDecoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                h1: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                                h2: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                                h3: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                                listBullet: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                                blockquote: TextStyle(
                                  color: theme.colorScheme.onSurfaceVariant.withOpacity(0.8),
                                  fontStyle: FontStyle.italic,
                                ),
                                blockquoteDecoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: theme.colorScheme.primary.withOpacity(0.5),
                                      width: 4,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                ),
              ),
              if (_showTimestamp)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4, right: 4),
                  child: Text(
                    widget.message.getFormattedTime(),
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}