import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const AiChatApp());
}

class AiChatApp extends StatelessWidget {
  const AiChatApp({super.key});
  static const String routeName = 'ai-screen';
  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF4FC3F7);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Chat',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryBlue,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: const AiChatScreen(),
    );
  }
}

enum MessageSender { user, ai }

class ChatMessage {
  final String text;
  final MessageSender sender;

  ChatMessage({required this.text, required this.sender});
}

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen>
    with TickerProviderStateMixin {
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hi! I'm your AI study assistant. How can I help today?",
      sender: MessageSender.ai,
    ),
    ChatMessage(
      text: "Explain recursion in simple terms.",
      sender: MessageSender.user,
    ),
    ChatMessage(
      text:
      "Recursion is when a function calls itself to solve smaller versions of a bigger problem.",
      sender: MessageSender.ai,
    ),
  ];

  bool _isTyping = false;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    // Small delay to scroll to bottom after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent + 80,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  Future<void> _handleSend(String text) async {
    if (text.trim().isEmpty) return;

    HapticFeedback.lightImpact();

    setState(() {
      _messages.add(ChatMessage(text: text.trim(), sender: MessageSender.user));
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulated AI typing delay
    await Future.delayed(const Duration(milliseconds: 900));

    setState(() {
      _messages.add(
        ChatMessage(
          text:
          "This is a mock response. In a real app, this would come from your AI backend.",
          sender: MessageSender.ai,
        ),
      );
      _isTyping = false;
    });

    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF4FC3F7);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF0F172A),
                Color(0xFF0B1220),
                Color(0xFF020617),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // AI avatar with subtle glow
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [primaryBlue, Color(0xFF81D4FA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: primaryBlue.withOpacity(0.55),
                    blurRadius: 18,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: const Center(
                child: Icon(
                  Icons.stars,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Mozakra AI",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 17,
                  ),
                ),
                Text(
                  "Online • responding instantly",
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF020617),
              Color(0xFF0B1120),
              Color(0xFF0F172A),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 4),
              Expanded(
                child: ClipRRect(
                  child: ListView.builder(
                    controller: _scrollController,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemCount: _messages.length + (_isTyping ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (_isTyping && index == _messages.length) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.0, vertical: 4.0),
                          child: TypingIndicator(),
                        );
                      }

                      final message = _messages[index];
                      final isUser = message.sender == MessageSender.user;

                      return AnimatedMessage(
                        key: ValueKey("${message.sender}-$index-${message.text}"),
                        child: ChatBubble(
                          text: message.text,
                          isUser: isUser,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 4),
              ChatInputBar(
                onSend: _handleSend,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Single message bubble with glassmorphism and rounded corners
class ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;

  const ChatBubble({
    super.key,
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF4FC3F7);

    final bubbleAlignment =
    isUser ? Alignment.centerRight : Alignment.centerLeft;
    final bubbleColor = isUser
        ? const LinearGradient(
      colors: [primaryBlue, Color(0xFF81D4FA)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    )
        : const LinearGradient(
      colors: [Color(0x33FFFFFF), Color(0x11FFFFFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final textColor = isUser ? Colors.black : Colors.white;

    return Align(
      alignment: bubbleAlignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 320,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                // Glass background for AI, solid gradient for user
                Container(
                  decoration: BoxDecoration(
                    gradient: bubbleColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: isUser
                          ? Colors.transparent
                          : Colors.white24.withOpacity(0.22),
                      width: 0.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: isUser
                            ? primaryBlue.withOpacity(0.35)
                            : Colors.black.withOpacity(0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Text(
                    text,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 14.5,
                      height: 1.4,
                    ),
                  ),
                ),
                if (!isUser)
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Message appearance animation (fade + slight slide)
class AnimatedMessage extends StatefulWidget {
  final Widget child;

  const AnimatedMessage({super.key, required this.child});

  @override
  State<AnimatedMessage> createState() => _AnimatedMessageState();
}

class _AnimatedMessageState extends State<AnimatedMessage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 260),
      vsync: this,
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Typing indicator with three bouncing dots
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _dot1;
  late final Animation<double> _dot2;
  late final Animation<double> _dot3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();

    _dot1 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
    );
    _dot2 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.15, 0.75, curve: Curves.easeInOut),
    );
    _dot3 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.3, 0.9, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildDot(Animation<double> animation) {
    const primaryBlue = Color(0xFF4FC3F7);

    return ScaleTransition(
      scale: Tween<double>(begin: 0.7, end: 1.0).animate(animation),
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: primaryBlue,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: primaryBlue.withOpacity(0.55),
              blurRadius: 10,
              spreadRadius: 0.5,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 120),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0x22FFFFFF),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white24.withOpacity(0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDot(_dot1),
              const SizedBox(width: 6),
              _buildDot(_dot2),
              const SizedBox(width: 6),
              _buildDot(_dot3),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating input bar with focus animation and send button animation
class ChatInputBar extends StatefulWidget {
  final ValueChanged<String> onSend;

  const ChatInputBar({super.key, required this.onSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar>
    with TickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  late final AnimationController _focusController;
  late final AnimationController _sendController;
  late final Animation<double> _sendScale;

  bool get _hasText => _controller.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focusController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: 0,
    );
    _sendController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
      lowerBound: 0.0,
      upperBound: 0.08,
    );
    _sendScale = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(
        parent: _sendController,
        curve: Curves.easeOut,
      ),
    );

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _focusController.forward();
      } else {
        _focusController.reverse();
      }
      setState(() {});
    });

    _controller.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _focusController.dispose();
    _sendController.dispose();
    super.dispose();
  }

  Future<void> _onSendPressed() async {
    final text = _controller.text;
    if (text.trim().isEmpty) return;

    await _sendController.forward();
    await _sendController.reverse();

    widget.onSend(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF4FC3F7);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      child: AnimatedBuilder(
        animation: _focusController,
        builder: (context, child) {
          final t = _focusController.value;
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                colors: [
                  const Color(0x66FFFFFF).withOpacity(0.06 + 0.06 * t),
                  const Color(0x11FFFFFF).withOpacity(0.04 + 0.04 * t),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(
                color: Color.lerp(
                  Colors.white24.withOpacity(0.15),
                  primaryBlue.withOpacity(0.7),
                  t,
                )!,
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 12),
                ),
                if (t > 0)
                  BoxShadow(
                    color: primaryBlue.withOpacity(0.3 * t),
                    blurRadius: 18,
                    spreadRadius: 0.5,
                  ),
              ],
            ),
            child: child,
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Row(
              children: [
                const SizedBox(width: 14),
                const Icon(
                  Icons.message_outlined,
                  size: 18,
                  color: Colors.white54,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: const TextStyle(color: Colors.white),
                    cursorColor: primaryBlue,
                    decoration: const InputDecoration(
                      hintText: "Ask me anything about your courses...",
                      hintStyle: TextStyle(
                        color: Colors.white54,
                        fontSize: 13.5,
                      ),
                      border: InputBorder.none,
                    ),
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _onSendPressed(),
                  ),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 6.0),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      splashColor: primaryBlue.withOpacity(0.3),
                      highlightColor: primaryBlue.withOpacity(0.15),
                      onTap: _hasText ? _onSendPressed : null,
                      child: ScaleTransition(
                        scale: _sendScale,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOut,
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: _hasText
                                  ? const [
                                primaryBlue,
                                Color(0xFF81D4FA),
                              ]
                                  : const [
                                Color(0x44FFFFFF),
                                Color(0x11FFFFFF),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: _hasText
                                ? [
                              BoxShadow(
                                color:
                                primaryBlue.withOpacity(0.45),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ]
                                : [],
                          ),
                          child: Icon(
                            Icons.send_rounded,
                            size: 18,
                            color:
                            _hasText ? Colors.black87 : Colors.white54,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}