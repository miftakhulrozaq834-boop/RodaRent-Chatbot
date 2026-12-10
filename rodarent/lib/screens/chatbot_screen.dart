
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color yellow = Color(0xFFFFC928);
const Color black = Color(0xFF171717);
const Color background = Color(0xFFF7F7F5);

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();

  final String apiUrl =
      'http://localhost/rodarent_bot/index.php';

  bool isLoading = false;

  final List<Map<String, String>> messages = [
    {
      'sender': 'bot',
      'text':
          'Halo Admin! 👋\nSelamat datang di RodaRent Assistant.\n\nSaya siap membantu Anda mengelola rental mobil. Silakan tanyakan sesuatu!'
    }
  ];

  final List<String> suggestions = [
    'Cara menambah mobil?',
    'Cara mencatat transaksi?',
    'Cara mengembalikan mobil?',
    'Melihat riwayat transaksi'
  ];

  Future<void> sendMessage([String? quickMessage]) async {
    final question =
        (quickMessage ?? controller.text).trim();

    if (question.isEmpty || isLoading) return;

    setState(() {
      messages.add({
        'sender': 'user',
        'text': question
      });
      isLoading = true;
    });

    controller.clear();
    scrollToBottom();

    try {
      final uri = Uri.parse(apiUrl).replace(
        queryParameters: {
          'key': 'qna-st407',
          'input': question,
        },
      );

      final response = await http
          .get(uri)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw Exception('Server error');
      }

      final data = jsonDecode(response.body);

      if (data['message'] != 'OK') {
        throw Exception(data['message']);
      }

      if (!mounted) return;

      setState(() {
        messages.add({
          'sender': 'bot',
          'text': data['response'].toString()
        });
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        messages.add({
          'sender': 'bot',
          'text':
              'Maaf Admin, koneksi ke server sedang bermasalah. Silakan coba kembali.'
        });
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
        scrollToBottom();
      }
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget buildMessage(Map<String, String> message) {
    final isUser = message['sender'] == 'user';

    return Align(
      alignment: isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isUser ? yellow : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(isUser ? 18 : 5),
            bottomRight: Radius.circular(isUser ? 5 : 18),
          ),
          border: isUser
              ? null
              : Border.all(color: Colors.black12),
        ),
        child: Text(
          message['text'] ?? '',
          style: TextStyle(
            color: black,
            fontSize: 14,
            height: 1.5,
            fontWeight: isUser
                ? FontWeight.w500
                : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget buildSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pertanyaan yang sering ditanyakan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: black,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: suggestions.map((item) {
            return ActionChip(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Colors.black12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              label: Text(
                item,
                style: const TextStyle(
                  fontSize: 12,
                  color: black,
                ),
              ),
              onPressed: isLoading
                  ? null
                  : () => sendMessage(item),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: black,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              height: 42,
              width: 42,
              decoration: BoxDecoration(
                color: yellow,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.smart_toy_rounded,
                color: black,
                size: 25,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RodaRent Assistant',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: black,
                  ),
                ),
                Text(
                  'Admin Assistant',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: const Icon(
              Icons.more_vert,
              color: black,
            ),
          )
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 11,
            ),
            color: yellow,
            child: const Row(
              children: [
                Icon(Icons.circle, size: 9, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  'Asisten siap membantu Anda',
                  style: TextStyle(
                    fontSize: 12,
                    color: black,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return buildMessage(messages[index]);
              },
            ),
          ),

          if (messages.length == 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: buildSuggestions(),
            ),

          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: black,
                    ),
                  ),
                  SizedBox(width: 9),
                  Text(
                    'RodaRent sedang mengetik...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),

          Container(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Colors.black12),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => sendMessage(),
                      decoration: InputDecoration(
                        hintText: 'Tulis pertanyaan...',
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: Colors.black45,
                        ),
                        filled: true,
                        fillColor: background,
                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 15,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(25),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    height: 49,
                    width: 49,
                    child: ElevatedButton(
                      onPressed: isLoading
                          ? null
                          : () => sendMessage(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: yellow,
                        foregroundColor: black,
                        elevation: 0,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Icon(Icons.send_rounded),
                    ),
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
