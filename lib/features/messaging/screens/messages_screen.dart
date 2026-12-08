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

  // Demo contacts. No Firebase or internet connection is required.
  final List<Map<String, dynamic>> people = [
    {'name': 'Anna Lee', 'initials': 'AL'},
    {'name': 'Mika Kim', 'initials': 'MK'},
    {'name': 'David Chen', 'initials': 'DC'},
    {'name': 'Sofia Martinez', 'initials': 'SM'},
    {'name': 'Alex Morgan', 'initials': 'AM'},
    {'name': 'Emma Wilson', 'initials': 'EW'},
    {'name': 'Noah Smith', 'initials': 'NS'},
    {'name': 'Olivia Brown', 'initials': 'OB'},
  ];

  late final List<Map<String, dynamic>> conversations = [
    _createConversation(
      name: 'Anna Lee',
      initials: 'AL',
      members: ['Anna Lee'],
      messages: [
        {'text': 'Hello! How are you?', 'isMe': false},
        {'text': 'I am good, thank you!', 'isMe': true},
        {'text': 'I love your latest design!', 'isMe': false},
      ],
    ),
    _createConversation(
      name: 'Mika Kim',
      initials: 'MK',
      members: ['Mika Kim'],
      messages: [
        {'text': 'Let’s discuss the project.', 'isMe': false},
      ],
    ),
    _createConversation(
      name: 'Creative Team',
      initials: 'CT',
      members: ['Anna Lee', 'Mika Kim', 'David Chen'],
      messages: [
        {'text': 'I will share the files.', 'isMe': true},
      ],
      isGroup: true,
    ),
  ];

  String searchQuery = '';

  Map<String, dynamic> _createConversation({
    required String name,
    required String initials,
    required List<String> members,
    List<Map<String, dynamic>> messages = const [],
    bool isGroup = false,
  }) {
    return {
      'name': name,
      'initials': initials,
      'members': List<String>.from(members),
      'messages': List<Map<String, dynamic>>.from(messages),
      'time': messages.isEmpty ? '' : 'Now',
      'isGroup': isGroup,
    };
  }

  List<Map<String, dynamic>> get filteredConversations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return conversations;

    return conversations.where((conversation) {
      final name = conversation['name'].toString().toLowerCase();
      final messages = conversation['messages'] as List;
      return name.contains(query) ||
          messages.any(
            (message) =>
                message['text'].toString().toLowerCase().contains(query),
          );
    }).toList();
  }

  String getLastMessage(Map<String, dynamic> conversation) {
    final messages = conversation['messages'] as List;
    if (messages.isEmpty) return 'Start a conversation';

    final last = messages.last as Map<String, dynamic>;
    return '${last['isMe'] == true ? 'You: ' : ''}${last['text']}';
  }

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first.isEmpty ? '?' : parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  void openChat(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          conversation: conversation,
          onUpdate: () {
            if (mounted) setState(() {});
          },
        ),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  void _startNewChat() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _NewChatSheet(
        people: people,
        onCreate: (selectedPeople, groupName) {
          if (selectedPeople.isEmpty) return;

          final isGroup = selectedPeople.length > 1;
          final name = isGroup
              ? (groupName.trim().isEmpty
                    ? selectedPeople.map((p) => p['name']).join(', ')
                    : groupName.trim())
              : selectedPeople.first['name'] as String;

          final existing = conversations.where((chat) {
            final members = List<String>.from(chat['members']);
            final selectedNames = selectedPeople
                .map((p) => p['name'] as String)
                .toList();
            return chat['isGroup'] == isGroup &&
                members.length == selectedNames.length &&
                members.toSet().containsAll(selectedNames);
          });

          if (existing.isNotEmpty) {
            openChat(existing.first);
            return;
          }

          final initials = isGroup ? 'GR' : _initialsFor(name);
          final conversation = _createConversation(
            name: name,
            initials: initials,
            members: selectedPeople
                .map((person) => person['name'] as String)
                .toList(),
            isGroup: isGroup,
          );

          setState(() {
            conversations.insert(0, conversation);
          });
          openChat(conversation);
        },
      ),
    );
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
                tooltip: 'New chat or group',
                onPressed: _startNewChat,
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
            onChanged: (value) => setState(() => searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search people or messages',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => searchQuery = '');
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent conversations',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton.icon(
                onPressed: _startNewChat,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('New chat'),
              ),
            ],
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
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  conversation['name'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (conversation['isGroup'] == true) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.groups,
                                  size: 16,
                                  color: AppColors.muted,
                                ),
                              ],
                            ],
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

class _NewChatSheet extends StatefulWidget {
  final List<Map<String, dynamic>> people;
  final void Function(List<Map<String, dynamic>> selected, String groupName)
  onCreate;

  const _NewChatSheet({required this.people, required this.onCreate});

  @override
  State<_NewChatSheet> createState() => _NewChatSheetState();
}

class _NewChatSheetState extends State<_NewChatSheet> {
  final Set<String> selectedNames = {};
  final TextEditingController _groupNameController = TextEditingController();
  String search = '';

  @override
  void dispose() {
    _groupNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.people.where((person) {
      return (person['name'] as String).toLowerCase().contains(
        search.toLowerCase(),
      );
    }).toList();

    final selectedPeople = widget.people
        .where((person) => selectedNames.contains(person['name']))
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'New message',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          const Text(
            'Choose one person or select several to create a group.',
            style: TextStyle(color: AppColors.muted, fontSize: 13),
          ),
          const SizedBox(height: 14),
          TextField(
            onChanged: (value) => setState(() => search = value),
            decoration: const InputDecoration(
              hintText: 'Search people',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          if (selectedNames.length > 1) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(
                hintText: 'Group name (optional)',
                prefixIcon: Icon(Icons.groups),
              ),
            ),
          ],
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final person = filtered[index];
                final name = person['name'] as String;
                final selected = selectedNames.contains(name);

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: MuseAvatar(initials: person['initials'], size: 42),
                  title: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  trailing: Checkbox(
                    value: selected,
                    onChanged: (value) {
                      setState(() {
                        if (value == true) {
                          selectedNames.add(name);
                        } else {
                          selectedNames.remove(name);
                        }
                      });
                    },
                  ),
                  onTap: () {
                    setState(() {
                      if (selected) {
                        selectedNames.remove(name);
                      } else {
                        selectedNames.add(name);
                      }
                    });
                  },
                );
              },
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: selectedPeople.isEmpty
                  ? null
                  : () => widget.onCreate(
                      selectedPeople,
                      _groupNameController.text,
                    ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.text,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                selectedPeople.length > 1
                    ? 'Create group (${selectedPeople.length})'
                    : 'Open chat',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Local demo chat. Messages are kept in memory while the app is running.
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

  List<Map<String, dynamic>> get messages =>
      (widget.conversation['messages'] as List).cast<Map<String, dynamic>>();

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

  Future<void> _deleteMessage(int index) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete message?'),
        content: const Text('This message will be removed from this chat.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true && mounted) {
      setState(() => messages.removeAt(index));
      widget.onUpdate();
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isGroup = widget.conversation['isGroup'] == true;
    final members = List<String>.from(widget.conversation['members']);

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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.conversation['name'],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    isGroup ? '${members.length} members' : 'Conversation',
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (isGroup)
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
              child: Text(
                'Members: ${members.join(', ')}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppColors.muted, fontSize: 11),
              ),
            ),
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Text(
                      'Say hello to start the conversation!',
                      style: TextStyle(color: AppColors.muted),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(18),
                    itemCount: messages.length,
                    itemBuilder: (context, index) {
                      final message = messages[index];
                      final isMe = message['isMe'] == true;

                      final bubble = Align(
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
                            border: isMe
                                ? null
                                : Border.all(color: AppColors.border),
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

                      if (!isMe) return bubble;

                      return Dismissible(
                        key: ValueKey(
                          '${index}_${message['text']}_${messages.length}',
                        ),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (_) async {
                          await _deleteMessage(index);
                          return false;
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                        ),
                        child: bubble,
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
