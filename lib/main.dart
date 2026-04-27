import 'package:flutter/material.dart';
import 'package:wtf_chatgpt_api_app/gemini_ai_chatbot.dart';
import 'package:wtf_chatgpt_api_app/gemini_chatbot.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: GeminiAIChatbotScreen(),
    );
  }
}
