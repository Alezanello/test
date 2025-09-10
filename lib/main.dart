import 'package:flutter/material.dart';
import 'html_editor.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HTML Editor Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: HtmlEditorDemoPage(),
    );
  }
}

class HtmlEditorDemoPage extends StatefulWidget {
  @override
  State<HtmlEditorDemoPage> createState() => _HtmlEditorDemoPageState();
}

class _HtmlEditorDemoPageState extends State<HtmlEditorDemoPage> {
  final HtmlEditorController _controller = HtmlEditorController();
  String _currentHtml = '';
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('HTML Editor Demo'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.code),
            onPressed: _showHtmlOutput,
            tooltip: 'Show HTML Output',
            iconSize: 24,
            splashRadius: 20,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: HtmlEditorWidget(
                controller: _controller,
                initialContent: '<h1>Welcome to HTML Editor Demo!</h1><p>Start editing here...</p><ul><li>Use the toolbar above</li><li>Try different formatting options</li></ul>',
                onContentChanged: (html) {
                  setState(() {
                    _currentHtml = html;
                  });
                  print('HTML changed: $html');
                },
                height: double.infinity,
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _setSampleContent,
                  icon: Icon(Icons.edit_document),
                  label: Text('Set Sample Content'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    minimumSize: Size(120, 48),
                    elevation: 2,
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _clearContent,
                  icon: Icon(Icons.clear),
                  label: Text('Clear'),
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    minimumSize: Size(120, 48),
                    elevation: 2,
                    foregroundColor: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _setSampleContent() {
    setState(() => _isLoading = true);
    _controller.setContent(
      '<h2>Sample Content</h2>'
      '<p>This is <strong>bold text</strong> and this is <em>italic text</em>.</p>'
      '<blockquote>This is a quote block.</blockquote>'
      '<ul>'
      '<li>First item</li>'
      '<li>Second item</li>'
      '<li>Third item</li>'
      '</ul>'
      '<p>Here is a <a href="https://flutter.dev">link to Flutter</a>.</p>'
      '<pre><code>print("Hello World!");</code></pre>'
    );
    setState(() => _isLoading = false);
  }

  void _clearContent() {
    setState(() => _isLoading = true);
    _controller.setContent('');
    setState(() => _isLoading = false);
  }

  void _showHtmlOutput() {
    _controller.getContent((html) {
      showDialog(
        context: context,
        barrierDismissible: true,
        builder: (dialogContext) => AlertDialog(
          title: Text('HTML Output'),
          content: Container(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Raw HTML:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: SelectableText(
                      html.isEmpty ? '<empty>' : html,
                      style: TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Character count: ${html.length}',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                minimumSize: Size(100, 44),
              ),
              child: Text(
                'Close',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      );
    });
  }
}