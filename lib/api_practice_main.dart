import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const ApiPracticeApp());
}

class ApiPracticeApp extends StatelessWidget {
  const ApiPracticeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ApiPracticeScreen(),
    );
  }
}

class ApiPracticeScreen extends StatefulWidget {
  const ApiPracticeScreen({super.key});

  @override
  State<ApiPracticeScreen> createState() => _ApiPracticeScreenState();
}

class _ApiPracticeScreenState extends State<ApiPracticeScreen> {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com';

  bool _loadingGet = false;
  bool _loadingPost = false;
  String _getResult = 'Press the GET button.';
  String _postResult = 'Press the POST button.';

  // GET: read one post from the server
  Future<void> _sendGet() async {
    setState(() {
      _loadingGet = true;
      _getResult = '';
    });
    String result;
    try {
      final response = await http
          .get(Uri.parse('$_baseUrl/posts/1'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        result = 'Success (status ${response.statusCode})\nTitle: ${data['title']}';
      } else {
        result = 'Error: server returned status ${response.statusCode}';
      }
    } catch (e) {
      result = 'Request failed. Check your internet connection and try again.';
    }
    if (!mounted) return;
    setState(() {
      _loadingGet = false;
      _getResult = result;
    });
  }

  // POST: send a new CampusFind report to the server
  Future<void> _sendPost() async {
    setState(() {
      _loadingPost = true;
      _postResult = '';
    });
    String result;
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/posts'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode({
              'title': 'Lost Blue Backpack',
              'body': 'Lost near the university cafeteria',
              'userId': 1,
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        result = 'Created (status ${response.statusCode})\nReturned ID: ${data['id']}';
      } else {
        result = 'Error: server returned status ${response.statusCode}';
      }
    } catch (e) {
      result = 'Request failed. Check your internet connection and try again.';
    }
    if (!mounted) return;
    setState(() {
      _loadingPost = false;
      _postResult = result;
    });
  }

  Widget _section({
    required String title,
    required String buttonText,
    required bool loading,
    required String result,
    required VoidCallback onPressed,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: loading ? null : onPressed,
              child: Text(buttonText),
            ),
            const SizedBox(height: 12),
            if (loading)
              const CircularProgressIndicator()
            else
              Text(result),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Practice - GET and POST')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section(
            title: 'GET request',
            buttonText: 'Send GET',
            loading: _loadingGet,
            result: _getResult,
            onPressed: _sendGet,
          ),
          _section(
            title: 'POST request',
            buttonText: 'Send POST',
            loading: _loadingPost,
            result: _postResult,
            onPressed: _sendPost,
          ),
        ],
      ),
    );
  }
}