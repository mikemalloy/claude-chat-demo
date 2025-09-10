import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';

class ChatInput extends StatefulWidget {
  const ChatInput({Key? key}) : super(key: key);

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _hasText = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    
    final provider = Provider.of<ChatProvider>(context, listen: false);
    provider.sendMessage(text);
    _controller.clear();
    _focusNode.requestFocus();
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLoading = Provider.of<ChatProvider>(context).isLoading;
    
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 4,
            color: theme.shadowColor.withOpacity(0.1),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          focusNode: _focusNode,
                          enabled: !isLoading,
                          maxLines: 5,
                          minLines: 1,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: isLoading ? 'Claude is thinking...' : 'Message Claude...',
                            hintStyle: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            counterText: '',
                          ),
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 16,
                          ),
                          onSubmitted: isLoading ? null : (_) => _sendMessage(),
                          textInputAction: TextInputAction.send,
                        ),
                      ),
                      if (_hasText && !isLoading)
                        IconButton(
                          icon: Icon(
                            Icons.clear,
                            color: theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
                          onPressed: () {
                            _controller.clear();
                            _focusNode.requestFocus();
                          },
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: isLoading 
                    ? theme.colorScheme.surfaceVariant
                    : (_hasText ? theme.colorScheme.primary : theme.colorScheme.surfaceVariant),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: (isLoading || !_hasText) ? null : _sendMessage,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    child: isLoading 
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                              ),
                            ),
                          )
                        : Icon(
                            Icons.send_rounded,
                            color: _hasText 
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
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