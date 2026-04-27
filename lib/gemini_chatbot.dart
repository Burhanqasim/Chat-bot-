import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:wtf_chatgpt_api_app/model.dart';

class GeminiChatbot extends StatefulWidget {
  const GeminiChatbot({super.key});

  @override
  State<GeminiChatbot> createState() => _GeminiChatbotState();
}

class _GeminiChatbotState extends State<GeminiChatbot> {

  // ⚠️ For learning only – never expose keys in production
  static const apiKey = "AIzaSyBJl7Ake5GnFMmb2FqCByrnFDx430RQstc";

  late final GenerativeModel modelAI;

  final TextEditingController promptController = TextEditingController();
  final List<ModelMessage> prompts = [];

  @override
  void initState() {
    super.initState();
    modelAI = GenerativeModel(
      model: "gemini-3-flash-preview",
      apiKey: apiKey,
    );
  }

  Future<void> sendMessage() async {
    final message = promptController.text.trim();
    if (message.isEmpty) return;

    // Add user message
    setState(() {
      prompts.add(
        ModelMessage(
          isPrompt: true,
          message: message,
          time: DateTime.now(),
        ),
      );
    });

    promptController.clear();

    // Get AI response
    final content = [Content.text(message)];
    final response = await modelAI.generateContent(content);

    setState(() {
      prompts.add(
        ModelMessage(
          isPrompt: false,
          message: response.text ?? "No response",
          time: DateTime.now(),
        ),
      );
    });
  }

  @override
  void dispose() {
    promptController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[100],
      appBar: AppBar(
        title: const Text("AI ChatBot"),
        backgroundColor: Colors.blue[100],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: prompts.length,
              itemBuilder: (context, index) {
                final prompt = prompts[index];

                return Align(
                  alignment: prompt.isPrompt
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: prompt.isPrompt
                          ? Colors.green
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      prompt.message,
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: promptController,
                    decoration: InputDecoration(
                      hintText: "Enter a prompt",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: sendMessage,
                  child: const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.green,
                    child: Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

