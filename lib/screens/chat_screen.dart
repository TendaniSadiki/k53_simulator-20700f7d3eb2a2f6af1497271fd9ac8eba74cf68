import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import 'dart:developer' as developer;
import '../constants/app_styles.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    developer.log('ChatScreen initialized', name: 'ChatScreen');
    _startSession();
  }

  Future<void> _startSession() async {
    developer.log('Starting session...', name: 'ChatScreen');
    setState(() => _isLoading = true);
    try {
      final aiService = Provider.of<AIService>(context, listen: false);
      await aiService.startSession();
      developer.log('Session started successfully', name: 'ChatScreen');
    } catch (e, stackTrace) {
      developer.log('Failed to start session: $e',
        name: 'ChatScreen',
        error: e,
        stackTrace: stackTrace
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start session: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
      developer.log('Finished session start process', name: 'ChatScreen');
    }
  }

  Future<void> _sendMessage() async {
    if (_messageController.text.isEmpty) return;

    final message = _messageController.text;
    developer.log('Sending message: "$message"', name: 'ChatScreen');
    _messageController.clear();
    setState(() {
      _messages.add({'sender': 'user', 'text': message});
      _isLoading = true;
    });

    try {
      final aiService = Provider.of<AIService>(context, listen: false);
      final response = await aiService.sendMessage(message);
      developer.log('Received AI response: ${response.length > 50 ? response.substring(0, 50) + "..." : response}',
        name: 'ChatScreen'
      );
      if (mounted) {
        setState(() {
          _messages.add({'sender': 'ai', 'text': response});
        });
      }
    } catch (e, stackTrace) {
      developer.log('Error sending message: $e',
        name: 'ChatScreen',
        error: e,
        stackTrace: stackTrace
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
      developer.log('Finished processing message', name: 'ChatScreen');
    }
  }

  @override
  Widget build(BuildContext context) {
    developer.log('Building ChatScreen with ${_messages.length} messages',
      name: 'ChatScreen'
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'K53 Practice Chat',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(AppDimensions.spacingM),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ListTile(
                  title: Align(
                    alignment: message['sender'] == 'user'
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.all(AppDimensions.spacingM),
                      decoration: BoxDecoration(
                        color: message['sender'] == 'user'
                            ? AppColors.primaryLight
                            : AppColors.gray100,
                        borderRadius: BorderRadius.circular(AppDimensions.borderRadiusM),
                      ),
                      child: Text(
                        message['text']!,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: message['sender'] == 'user'
                              ? AppColors.primaryDark
                              : AppColors.gray800,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) LinearProgressIndicator(color: AppColors.primary),
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingM),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Ask about K53 rules...',
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.gray500,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadiusM,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingM,
                        vertical: AppDimensions.spacingS,
                      ),
                    ),
                    style: AppTextStyles.bodyMedium,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingS),
                IconButton(
                  icon: Icon(Icons.send, color: AppColors.primary),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    developer.log('Disposing ChatScreen', name: 'ChatScreen');
    _messageController.dispose();
    try {
      Provider.of<AIService>(context, listen: false).endSession();
      developer.log('Session ended successfully', name: 'ChatScreen');
    } catch (e, stackTrace) {
      developer.log('Error ending session: $e',
        name: 'ChatScreen',
        error: e,
        stackTrace: stackTrace
      );
    }
    super.dispose();
  }
}