import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TournamentChatWidget extends StatefulWidget {
  final String gameName;
  final bool isTournament;
  final String? tournamentId;

  const TournamentChatWidget({
    super.key,
    required this.gameName,
    required this.isTournament,
    this.tournamentId,
  });

  @override
  State<TournamentChatWidget> createState() => _TournamentChatWidgetState();
}

class _TournamentChatWidgetState extends State<TournamentChatWidget> {
  final supabase = Supabase.instance.client;
  final TextEditingController chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode focusNode = FocusNode();

  RealtimeChannel? _chatChannel;

  int _onlineCount = 1;
  List<String> _typingUsers = [];

  bool _isBanned = false;
  bool _isAdmin = false;
  bool _canChatInTournament = false;
  bool _isUpdatingSeenStatus = false;

  late final Stream<List<Map<String, dynamic>>> _chatStream;

  @override
  void initState() {
    super.initState();

    _chatStream = supabase
        .from('livestream_chat_messages')
        .stream(primaryKey: ['id']).eq('game_name', widget.gameName);

    _checkBanStatus();
    _checkUserRoleAndPermission();
    _setupRealtimePresence();

    chatController.addListener(() {
      _sendTypingStatus(chatController.text.isNotEmpty);
    });
  }

  @override
  void dispose() {
    chatController.dispose();
    _scrollController.dispose();
    focusNode.dispose();

    if (_chatChannel != null) {
      supabase.removeChannel(_chatChannel!);
    }

    super.dispose();
  }

  bool get _canSendChat {
  return !_isBanned;
}

  String formatTime(String time) {
    try {
      final date = DateTime.parse(time);
      final bdTime = date.add(const Duration(hours: 6));

      int hour = bdTime.hour % 12;
      if (hour == 0) hour = 12;

      return "$hour:${bdTime.minute.toString().padLeft(2, '0')} ${bdTime.hour >= 12 ? 'PM' : 'AM'}";
    } catch (_) {
      return "";
    }
  }

  Future<void> _checkUserRoleAndPermission() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final profile = await supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      final bool admin = profile != null && profile['role'] == 'admin';

      if (admin) {
        if (!mounted) return;

        setState(() {
          _isAdmin = true;
          _canChatInTournament = true;
        });

        return;
      }

      final registration = await supabase
          .from('tournament_registrations')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (!mounted) return;

      setState(() {
        _isAdmin = false;
        _canChatInTournament = registration != null;
      });
    } catch (e) {
      debugPrint("Tournament Chat Permission Error = $e");

      if (!mounted) return;

      setState(() {
        _isAdmin = false;
        _canChatInTournament = false;
      });
    }
  }

  Future<void> _checkBanStatus() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final res = await supabase
          .from('banned_users')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (res != null && mounted) {
        setState(() {
          _isBanned = true;
        });
      }
    } catch (_) {}
  }

  void _setupRealtimePresence() {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    final String name = user.userMetadata?['full_name'] ??
        user.email?.split('@')[0] ??
        "Player";

    _chatChannel = supabase.channel(
      'room:${widget.gameName}',
      opts: const RealtimeChannelConfig(self: true),
    );

    _chatChannel!
        .onPresenceSync((payload) {
          if (_chatChannel == null) return;

          int count = 0;
          List<String> typing = [];

          final currentState = _chatChannel!.presence.state;

          currentState.forEach((key, value) {
            count++;

            for (var client in value) {
              if (client.payload != null) {
                final Map<String, dynamic> payloadData =
                    Map<String, dynamic>.from(client.payload as Map);

                if (payloadData['is_typing'] == true &&
                    payloadData['user_id'] != user.id) {
                  typing.add(payloadData['user_name'].toString());
                }
              }
            }
          });

          if (!mounted) return;

          setState(() {
            _onlineCount = count > 0 ? count : 1;
            _typingUsers = typing;
          });
        })
        .subscribe((status, response) async {
          if (status == RealtimeSubscribeStatus.subscribed &&
              _chatChannel != null) {
            await _chatChannel!.track({
              'user_id': user.id,
              'user_name': name,
              'is_typing': false,
            });
          }
        });
  }

  void _sendTypingStatus(bool isTyping) {
    if (!_canSendChat) return;

    final user = supabase.auth.currentUser;
    if (user == null || _chatChannel == null) return;

    final String name = user.userMetadata?['full_name'] ??
        user.email?.split('@')[0] ??
        (_isAdmin ? "Admin" : "Player");

    _chatChannel!.track({
      'user_id': user.id,
      'user_name': name,
      'is_typing': isTyping,
    });
  }

  Future<void> _markMessagesAsSeen(List<Map<String, dynamic>> messages) async {
    if (_isUpdatingSeenStatus) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final unseenMessageIds = messages
        .where(
          (msg) =>
              msg['user_id'] != user.id &&
              (msg['is_seen'] == false || msg['is_seen'] == null),
        )
        .map((msg) => msg['id'])
        .toList();

    if (unseenMessageIds.isEmpty) return;

    _isUpdatingSeenStatus = true;

    try {
      await supabase
          .from('livestream_chat_messages')
          .update({'is_seen': true}).inFilter('id', unseenMessageIds);
    } catch (_) {
    } finally {
      await Future.delayed(const Duration(seconds: 4));
      _isUpdatingSeenStatus = false;
    }
  }

  Future<void> sendMessage({String? imageUrl}) async {
    if (!_canSendChat) return;

    final user = supabase.auth.currentUser;
    if (user == null) return;

    final textToSend = chatController.text.trim();

    if (textToSend.isEmpty && imageUrl == null) return;

    chatController.clear();
    _sendTypingStatus(false);

    try {
      final String displayName = user.userMetadata?['full_name'] ??
          user.email?.split('@')[0] ??
          (_isAdmin ? "Admin" : "Player");

      await supabase.from('livestream_chat_messages').insert({
        'user_id': user.id,
        'user_name': _isAdmin ? "Admin • $displayName" : displayName,
        'game_name': widget.gameName,
        'message': imageUrl != null ? "[Image Attachment]" : textToSend,
        'image_url': imageUrl,
        'is_seen': false,
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'is_pinned': false,
        'reactions': {},
      });

      Future.delayed(
        const Duration(milliseconds: 200),
        () => _scrollToBottom(),
      );
    } catch (e) {
      debugPrint("Send Message Error = $e");
    }
  }

  Future<void> _pickAndUploadImage() async {
    if (!_canSendChat) return;

    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );

    if (pickedFile == null) return;

    try {
      final file = File(pickedFile.path);
      final fileExt = pickedFile.path.split('.').last;
      final fileName = '${DateTime.now().toIso8601String()}.$fileExt';

      await supabase.storage.from('chat_attachments').upload(fileName, file);

      final String publicUrl =
          supabase.storage.from('chat_attachments').getPublicUrl(fileName);

      sendMessage(imageUrl: publicUrl);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Upload failed: $e'),
        ),
      );
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;

    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  String _chatHintText() {
  if (_isBanned) return "You are banned";
  if (_isAdmin) return "Write a message as Admin...";
  return "Write a message...";
}

  @override
  Widget build(BuildContext context) {
    final currentUser = supabase.auth.currentUser;

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFFF8FAFC),
            border: Border(
              bottom: BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline,
                size: 16,
                color: Color(0xFF64748B),
              ),
              const SizedBox(width: 8),
              const Text(
                "Live Match Chat",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF334155),
                ),
              ),
              if (_isAdmin) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF7ED),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFF97316),
                    ),
                  ),
                  child: const Text(
                    "ADMIN",
                    style: TextStyle(
                      color: Color(0xFFC2410C),
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.circle,
                      color: Color(0xFF22C55E),
                      size: 7,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "$_onlineCount Watching",
                      style: const TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Chat Body
        Expanded(
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _chatStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Text("Error: ${snapshot.error}"),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final messages =
                  List<Map<String, dynamic>>.from(snapshot.data ?? []);

              messages.sort(
                (a, b) => DateTime.parse(a['created_at'])
                    .compareTo(DateTime.parse(b['created_at'])),
              );

              if (messages.isNotEmpty) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _markMessagesAsSeen(messages),
                );
              }

              if (messages.isEmpty) {
                return const Center(
                  child: Text(
                    'Welcome to the stream chat room!',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 13,
                    ),
                  ),
                );
              }

              return ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  final msg = messages[index];

                  final isMe =
                      currentUser != null && msg['user_id'] == currentUser.id;

                  final bool messageFromAdmin =
                      msg['user_name'].toString().startsWith("Admin •");

                  final bool isSeen = msg['is_seen'] == true;

                  return Align(
                    alignment:
                        isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.75,
                      ),
                      padding: const EdgeInsets.fromLTRB(12, 7, 12, 3),
                      decoration: BoxDecoration(
                        color: messageFromAdmin
                            ? const Color(0xFFFFF7ED)
                            : isMe
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.only(
                          topLeft: const Radius.circular(12),
                          topRight: const Radius.circular(12),
                          bottomLeft: isMe
                              ? const Radius.circular(12)
                              : const Radius.circular(0),
                          bottomRight: isMe
                              ? const Radius.circular(0)
                              : const Radius.circular(12),
                        ),
                        border: messageFromAdmin
                            ? Border.all(
                                color: const Color(0xFFF97316),
                                width: 1,
                              )
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isMe)
                            Text(
                              msg['user_name'] ?? "User",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: messageFromAdmin
                                    ? const Color(0xFFC2410C)
                                    : const Color(0xFF0034E6),
                                fontSize: 11,
                              ),
                            ),
                          if (msg['image_url'] != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  msg['image_url'],
                                  width: 180,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          else
                            Text(
                              msg['message'] ?? "",
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.15,
                                color: Color(0xFF0F172A),
                              ),
                            ),

                          const SizedBox(height: 1),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Spacer(), // টাইম এবং টিককে ডান কোনায় পুশ করার জন্য
                              Text(
                                formatTime(msg['created_at'] ?? ""),
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              if (isMe) ...[
                                const SizedBox(width: 4),
                                Icon(
                                  isSeen ? Icons.done_all : Icons.done,
                                  size: 14,
                                  color: isSeen 
                                      ? const Color(0xFF22C55E) // মেসেজ দেখলে সবুজ/ব্লু ডাবল টিক
                                      : Colors.grey.shade500,  // না দেখলে সিঙ্গেল ধূসর টিক
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),

        if (_typingUsers.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "${_typingUsers.join(', ')} typing...",
                style: const TextStyle(
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF64748B),
                  fontSize: 11,
                ),
              ),
            ),
          ),

        // Input Field Area
        Container(
          padding: const EdgeInsets.only(
            left: 12,
            right: 12,
            bottom: 12,
            top: 8,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(
                color: Color(0xFFE2E8F0),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: chatController,
                          focusNode: focusNode,
                          enabled: _canSendChat,
                          style: const TextStyle(fontSize: 14),
                          decoration: InputDecoration(
                            hintText: _chatHintText(),
                            border: InputBorder.none,
                            hintStyle: TextStyle(
                              color: !_canSendChat
                                  ? Colors.red.shade400
                                  : const Color(0xFF94A3B8),
                              fontSize: 13.5,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.attach_file,
                          color: Color(0xFF64748B),
                          size: 20,
                        ),
                        onPressed: _canSendChat ? _pickAndUploadImage : null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(
                  Icons.send,
                  color: Color(0xFF22C55E),
                ),
                onPressed: _canSendChat ? () => sendMessage() : null,
              ),
            ],
          ),
        ),
      ],
    );
  }
}