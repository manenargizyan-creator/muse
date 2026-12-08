import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/muse_avatar.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> conversations = [
    {
      'name': 'Anna Lee',
      'initials': 'AL',
      'time': '10:42',
      'messages': [
        {'text': 'Hello! How are you?', 'isMe': false},
        {'text': 'I am good, thank you!', 'isMe': true},
        {'text': 'I love your latest design!', 'isMe': false},
      ],
    },
    {
      'name': 'Mika Kim',
      'initials': 'MK',
      'time': 'Yesterday',
      'messages': [
        {'text': 'Let’s discuss the project.', 'isMe': false},
      ],
    },
    {
      'name': 'Creative Team',
      'initials': 'CT',
      'time': 'Mon',
      'messages': [
        {'text': 'I will share the files.', 'isMe': true},
      ],
    },
  ];

  String searchQuery = '';

  List<Map<String, dynamic>> get filteredConversations {
    return conversations.where((conversation) {
      final name = conversation['name'].toString().toLowerCase();
      return name.contains(searchQuery.toLowerCase());
    }).toList();
  }

  String getLastMessage(Map<String, dynamic> conversation) {
    final messages = conversation['messages'] as List;

    if (messages.isEmpty) return 'No messages yet';

    final last = messages.last;

    return '${last['isMe'] == true ? 'You: ' : ''}${last['text']}';
  }

  void openChat(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChatScreen(
          conversation: conversation,
          onUpdate: () {
            setState(() {
              conversation['time'] = 'Now';
            });
          },
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = filteredConversations;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Messages',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text,
                ),
              ),
              IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    searchQuery = '';
                  });
                },
                icon: const Icon(Icons.edit_square),
              ),
            ],
          ),

          const SizedBox(height: 7),

          const Text(
            'Your conversations and collaborations.',
            style: TextStyle(color: AppColors.muted),
          ),

          const SizedBox(height: 22),

          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                searchQuery = value;
              });
            },
            decoration: InputDecoration(
              hintText: 'Search people or messages',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),

          const SizedBox(height: 22),

          const Text(
            'Recent conversations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),

          const SizedBox(height: 12),

          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(
                child: Text(
                  'No conversations found.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ),

          ...filtered.map((conversation) {
            return GestureDetector(
              onTap: () => openChat(conversation),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    MuseAvatar(initials: conversation['initials'], size: 48),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            conversation['name'],
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            getLastMessage(conversation),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      conversation['time'],
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),

                    const SizedBox(width: 5),

                    const Icon(Icons.chevron_right, color: AppColors.muted),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// CHAT SCREEN

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;
  final VoidCallback onUpdate;

  const ChatScreen({
    super.key,
    required this.conversation,
    required this.onUpdate,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();

  List get messages => widget.conversation['messages'];

  void sendMessage() {
    final text = _messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add({'text': text, 'isMe': true});

      widget.conversation['time'] = 'Now';
    });

    _messageController.clear();
    widget.onUpdate();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.text),
        ),
        title: Row(
          children: [
            MuseAvatar(initials: widget.conversation['initials'], size: 38),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.conversation['name'],
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Conversation',
                  style: TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final isMe = message['isMe'] == true;

                return Align(
                  alignment: isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isMe ? AppColors.text : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: isMe ? null : Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      message['text'],
                      style: TextStyle(
                        color: isMe ? Colors.white : AppColors.text,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 18),
            color: Colors.white,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      textCapitalization: TextCapitalization.sentences,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Write a message...',
                        filled: true,
                        fillColor: const Color(0xFFF5F5F7),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  IconButton(
                    onPressed: sendMessage,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.text,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
