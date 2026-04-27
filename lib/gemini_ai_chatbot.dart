import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:wtf_chatgpt_api_app/model.dart'; // Keep your existing model import

class GeminiAIChatbotScreen extends StatefulWidget {
  const GeminiAIChatbotScreen({super.key});

  @override
  State<GeminiAIChatbotScreen> createState() => _GeminiAIChatbotScreenState();
}

class _GeminiAIChatbotScreenState extends State<GeminiAIChatbotScreen> {
 
  static const apiKey = "your api key";

  late final GenerativeModel modelAI;
  final TextEditingController promptController = TextEditingController();
  final List<ModelMessage> prompts = [];
  final ScrollController _scrollController = ScrollController(); // Auto-scroll
  bool isLoading = false; // To show loading spinner

  @override
  void initState() {
    super.initState();
    modelAI = GenerativeModel(
      model: "gemini-3-flash-preview",
      apiKey: apiKey,
    );
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> sendMessage() async {
    final message = promptController.text.trim();
    if (message.isEmpty) return;

    setState(() {
      isLoading = true; // Start loading
      prompts.add(
        ModelMessage(
          isPrompt: true,
          message: message,
          time: DateTime.now(),
        ),
      );
    });

    promptController.clear();
    _scrollToBottom();

    try {
      // 1. Send Request
      final content = [Content.text(message)];
      // above code ne mere msg ko convert kia ase msg me ko jis form me model ko msg chaie he
      // [ ... ] → Gemini expects a list of messages, not a single string
      // content class se text string form me tabhi Content.text(input)
      final response = await modelAI.generateContent(content);

      // 2. Check for Valid Response
      setState(() {
        prompts.add(
          ModelMessage(
            isPrompt: false,
            message: response.text ?? "Empty response from API.",
            time: DateTime.now(),
          ),
        );
      });
    } catch (e) {
      // 3. CATCH ERRORS HERE
      // This will print the actual error to your phone screen
      setState(() {
        prompts.add(
          ModelMessage(
            isPrompt: false,
            message: "Error: $e",
            time: DateTime.now(),
          ),
        );
      });
    } finally {
      // 4. Stop Loading regardless of success or failure
      setState(() {
        isLoading = false;
      });
      _scrollToBottom();
    }
  }

  @override
  void dispose() {
    promptController.dispose();
    _scrollController.dispose();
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
              controller: _scrollController, // Attach scroll controller
              itemCount: prompts.length,
              itemBuilder: (context, index) {
                final prompt = prompts[index];
                return Align(
                  alignment: prompt.isPrompt // user prompt he to right otherwise left
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.all(10),
                    padding: const EdgeInsets.all(15),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.7), // Limit width
                    decoration: BoxDecoration( // user promt he to green otehrwise grey or error wala red
                      color: prompt.isPrompt
                          ? Colors.green
                          : (prompt.message.startsWith("Error:") ? Colors.red.shade300 : Colors.white),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      prompt.message,
                      style: TextStyle(
                        fontSize: 16,
                        // user prompt he to white otherwise black
                        color: prompt.isPrompt ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Loading Indicator
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: CircularProgressIndicator(),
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
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: isLoading ? null : sendMessage, // Disable button while loading
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: isLoading ? Colors.grey : Colors.green,
                    child: const Icon(Icons.send, color: Colors.white),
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
