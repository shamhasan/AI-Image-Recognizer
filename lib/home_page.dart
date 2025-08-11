import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_to_text_with_ai/ai_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? _image;
  String? _description;
  bool isLoading = false;
  final _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxHeight: 1080,
        maxWidth: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _image = File(pickedFile.path);
        });
        await _analyzeImage();
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _analyzeImage() async {
    if (_image == null) return;
    setState(() {
      isLoading = true;
    });

    try {
      final description = await AiService().analyzeImage(_image!);
      setState(() {
        _description = description;
        isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Apa itu image translator'),
      ),
      body: Column(
        children: [
          //image
          Container(
            height: 300,
            color: Colors.grey.shade300,
            child:
                _image != null
                    ? Image.file(_image!)
                    : const Center(child: Text('Choose an Image!')),
          ),
          const SizedBox(height: 20),
          //button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // button take photo
              ElevatedButton(
                onPressed: () => _pickImage(ImageSource.camera),
                child: Text('Take Photo'),
              ),
              // button take image from gallery
              ElevatedButton(
                onPressed: () => _pickImage(ImageSource.gallery),
                child: Text('Pick from Gallery'),
              ),
            ],
          ),

          // description
          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_description != null)
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  child: GptMarkdown(
                    _description!,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
