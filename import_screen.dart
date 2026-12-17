import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

class ImportScreen extends StatefulWidget {
  const ImportScreen({Key? key}) : super(key: key);

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  bool _isImporting = false;
  String? _importedFilePath;

  Future<void> _pickAndImportFile() async {
    setState(() {
      _isImporting = true;
    });

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['mp3', 'wav', 'm4a', 'aac', 'pdf', 'txt', 'docx'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final selectedFile = File(result.files.single.path!);
        
        // Copy file to app documents directory
        final appDocDir = await getApplicationDocumentsDirectory();
        final fileName = selectedFile.path.split('/').last;
        final savedPath = '\${appDocDir.path}/$fileName';
        
        await selectedFile.copy(savedPath);
        
        setState(() {
          _importedFilePath = savedPath;
          _isImporting = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فایل با موفقیت وارد شد: $fileName')),
        );
      } else {
        setState(() {
          _isImporting = false;
        });
      }
    } catch (e) {
      setState(() {
        _isImporting = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطا در وارد کردن فایل: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('وارد کردن فایل'),
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                size: 100,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 20),
              const Text(
                'وارد کردن فایل صوتی یا متنی',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                'فایل‌های mp3، wav، pdf، txt را برای همگام‌سازی انتخاب کنید',
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              if (_isImporting)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  onPressed: _pickAndImportFile,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('انتخاب فایل'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              if (_importedFilePath != null) ...[
                const SizedBox(height: 30),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green, size: 40),
                        const SizedBox(height: 10),
                        Text(
                          'فایل وارد شده:',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _importedFilePath!.split('/').last,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 15),
                        ElevatedButton(
                          onPressed: () {
                            // Navigate to player or sync screen
                          },
                          child: const Text('مشاهده در پخش‌کننده'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
