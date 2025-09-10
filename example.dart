import 'dart:html' as html;
import 'dart:js' as js;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class HtmlEditorWidget extends StatefulWidget {
  final String initialContent;
  final Function(String)? onContentChanged;
  final double height;

  const HtmlEditorWidget({
    Key? key,
    this.initialContent = '',
    this.onContentChanged,
    this.height = 400,
  }) : super(key: key);

  @override
  State<HtmlEditorWidget> createState() => _HtmlEditorWidgetState();
}

class _HtmlEditorWidgetState extends State<HtmlEditorWidget> {
  final String _viewId = 'html-editor-${DateTime.now().millisecondsSinceEpoch}';
  late html.IFrameElement _iFrame;

  @override
  void initState() {
    super.initState();
    _registerViewFactory();
  }

  void _registerViewFactory() {
    // Register the view factory only once
    // ignore: undefined_prefixed_name
    ui.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) {
        _iFrame = html.IFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..srcdoc = _getHtmlContent();

        // Wait for iframe to load then initialize
        _iFrame.onLoad.listen((event) {
          _initializeEditor();
        });

        return _iFrame;
      },
    );
  }

  String _getHtmlContent() {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  
  <!-- TipTap Editor CSS -->
  <style>
    * {
      margin: 0;
      padding: 0;
      box-sizing: border-box;
    }
    
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
      padding: 0;
      margin: 0;
    }
    
    .editor-container {
      height: 100vh;
      display: flex;
      flex-direction: column;
    }
    
    .toolbar {
      background: #f8f9fa;
      border-bottom: 1px solid #dee2e6;
      padding: 10px;
      display: flex;
      gap: 5px;
      flex-wrap: wrap;
    }
    
    .toolbar button {
      background: white;
      border: 1px solid #dee2e6;
      border-radius: 4px;
      padding: 6px 12px;
      cursor: pointer;
      font-size: 14px;
      color: #495057;
      transition: all 0.2s;
    }
    
    .toolbar button:hover {
      background: #e9ecef;
      border-color: #adb5bd;
    }
    
    .toolbar button.active {
      background: #007bff;
      color: white;
      border-color: #007bff;
    }
    
    .toolbar .separator {
      width: 1px;
      background: #dee2e6;
      margin: 0 5px;
    }
    
    .editor-content {
      flex: 1;
      overflow-y: auto;
      padding: 20px;
    }
    
    .ProseMirror {
      min-height: 100%;
      outline: none;
    }
    
    .ProseMirror p {
      margin: 0 0 1em 0;
    }
    
    .ProseMirror h1 {
      font-size: 2em;
      margin: 0.67em 0;
    }
    
    .ProseMirror h2 {
      font-size: 1.5em;
      margin: 0.75em 0;
    }
    
    .ProseMirror h3 {
      font-size: 1.17em;
      margin: 0.83em 0;
    }
    
    .ProseMirror ul,
    .ProseMirror ol {
      margin: 1em 0;
      padding-left: 2em;
    }
    
    .ProseMirror blockquote {
      border-left: 3px solid #dee2e6;
      margin: 1em 0;
      padding-left: 1em;
      color: #6c757d;
    }
    
    .ProseMirror pre {
      background: #f8f9fa;
      border-radius: 4px;
      padding: 12px;
      margin: 1em 0;
      overflow-x: auto;
    }
    
    .ProseMirror code {
      background: #f8f9fa;
      padding: 2px 4px;
      border-radius: 3px;
      font-family: 'Courier New', monospace;
    }
    
    .ProseMirror a {
      color: #007bff;
      text-decoration: underline;
    }
    
    .ProseMirror hr {
      border: none;
      border-top: 1px solid #dee2e6;
      margin: 2em 0;
    }
  </style>
</head>
<body>
  <div class="editor-container">
    <div class="toolbar">
      <button onclick="toggleBold()" title="Bold">B</button>
      <button onclick="toggleItalic()" title="Italic">I</button>
      <button onclick="toggleUnderline()" title="Underline">U</button>
      <button onclick="toggleStrike()" title="Strikethrough">S</button>
      <div class="separator"></div>
      <button onclick="setHeading(1)" title="Heading 1">H1</button>
      <button onclick="setHeading(2)" title="Heading 2">H2</button>
      <button onclick="setHeading(3)" title="Heading 3">H3</button>
      <button onclick="setParagraph()" title="Paragraph">P</button>
      <div class="separator"></div>
      <button onclick="toggleBulletList()" title="Bullet List">• List</button>
      <button onclick="toggleOrderedList()" title="Ordered List">1. List</button>
      <button onclick="toggleBlockquote()" title="Blockquote">" Quote</button>
      <button onclick="toggleCodeBlock()" title="Code Block">&lt;/&gt;</button>
      <div class="separator"></div>
      <button onclick="insertLink()" title="Insert Link">🔗</button>
      <button onclick="insertHorizontalRule()" title="Horizontal Rule">—</button>
      <div class="separator"></div>
      <button onclick="undo()" title="Undo">↶</button>
      <button onclick="redo()" title="Redo">↷</button>
      <button onclick="clearFormat()" title="Clear Format">Clear</button>
    </div>
    <div class="editor-content">
      <div id="editor"></div>
    </div>
  </div>

  <!-- TipTap and dependencies -->
  <script type="module">
    import { Editor } from 'https://esm.sh/@tiptap/core@2.1.13';
    import StarterKit from 'https://esm.sh/@tiptap/starter-kit@2.1.13';
    import Underline from 'https://esm.sh/@tiptap/extension-underline@2.1.13';
    import Link from 'https://esm.sh/@tiptap/extension-link@2.1.13';

    let editor;

    // Initialize the editor
    function initEditor() {
      editor = new Editor({
        element: document.querySelector('#editor'),
        extensions: [
          StarterKit,
          Underline,
          Link.configure({
            openOnClick: false,
            HTMLAttributes: {
              target: '_blank',
              rel: 'noopener noreferrer'
            }
          })
        ],
        content: '',
        onUpdate: ({ editor }) => {
          // Send content to Flutter
          const html = editor.getHTML();
          window.parent.postMessage({
            type: 'contentChanged',
            content: html
          }, '*');
        }
      });

      // Make editor globally accessible
      window.editor = editor;

      // Notify Flutter that editor is ready
      window.parent.postMessage({
        type: 'editorReady'
      }, '*');
    }

    // Toolbar functions
    window.toggleBold = () => editor?.chain().focus().toggleBold().run();
    window.toggleItalic = () => editor?.chain().focus().toggleItalic().run();
    window.toggleUnderline = () => editor?.chain().focus().toggleUnderline().run();
    window.toggleStrike = () => editor?.chain().focus().toggleStrike().run();
    window.setHeading = (level) => editor?.chain().focus().toggleHeading({ level }).run();
    window.setParagraph = () => editor?.chain().focus().setParagraph().run();
    window.toggleBulletList = () => editor?.chain().focus().toggleBulletList().run();
    window.toggleOrderedList = () => editor?.chain().focus().toggleOrderedList().run();
    window.toggleBlockquote = () => editor?.chain().focus().toggleBlockquote().run();
    window.toggleCodeBlock = () => editor?.chain().focus().toggleCodeBlock().run();
    window.insertHorizontalRule = () => editor?.chain().focus().setHorizontalRule().run();
    window.undo = () => editor?.chain().focus().undo().run();
    window.redo = () => editor?.chain().focus().redo().run();
    window.clearFormat = () => editor?.chain().focus().clearNodes().unsetAllMarks().run();
    
    window.insertLink = () => {
      const url = prompt('Enter URL:');
      if (url) {
        editor?.chain().focus().setLink({ href: url }).run();
      }
    };

    // Message handler for Flutter communication
    window.addEventListener('message', (event) => {
      if (event.data.type === 'setContent') {
        editor?.commands.setContent(event.data.content);
      } else if (event.data.type === 'getContent') {
        const html = editor?.getHTML() || '';
        window.parent.postMessage({
          type: 'contentResponse',
          content: html
        }, '*');
      }
    });

    // Initialize editor when DOM is ready
    if (document.readyState === 'loading') {
      document.addEventListener('DOMContentLoaded', initEditor);
    } else {
      initEditor();
    }
  </script>
</body>
</html>
    ''';
  }

  void _initializeEditor() {
    // Set up message listener for communication from iframe
    html.window.addEventListener('message', (event) {
      final messageEvent = event as html.MessageEvent;
      final data = messageEvent.data as Map;
      
      if (data['type'] == 'contentChanged') {
        final content = data['content'] as String;
        widget.onContentChanged?.call(content);
      } else if (data['type'] == 'editorReady') {
        // Set initial content when editor is ready
        if (widget.initialContent.isNotEmpty) {
          setContent(widget.initialContent);
        }
      }
    });
  }

  // Public methods to interact with the editor
  void setContent(String htmlContent) {
    _sendMessage({
      'type': 'setContent',
      'content': htmlContent,
    });
  }

  void getContent(Function(String) callback) {
    // Set up one-time listener for content response
    final listener = html.window.addEventListener('message', (event) {
      final messageEvent = event as html.MessageEvent;
      final data = messageEvent.data as Map;
      
      if (data['type'] == 'contentResponse') {
        callback(data['content'] as String);
      }
    });

    _sendMessage({'type': 'getContent'});
  }

  void _sendMessage(Map<String, dynamic> message) {
    final iFrameWindow = _iFrame.contentWindow;
    if (iFrameWindow != null) {
      iFrameWindow.postMessage(message, '*');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.height,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: HtmlElementView(
          viewType: _viewId,
        ),
      ),
    );
  }
}

// Example usage
class HtmlEditorExample extends StatefulWidget {
  @override
  _HtmlEditorExampleState createState() => _HtmlEditorExampleState();
}

class _HtmlEditorExampleState extends State<HtmlEditorExample> {
  final GlobalKey<_HtmlEditorWidgetState> _editorKey = GlobalKey();
  String _currentHtml = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('HTML Editor Example'),
        actions: [
          IconButton(
            icon: Icon(Icons.code),
            onPressed: () {
              // Get current HTML content
              _editorKey.currentState?.getContent((html) {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('HTML Output'),
                    content: SingleChildScrollView(
                      child: SelectableText(html),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Close'),
                      ),
                    ],
                  ),
                );
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: HtmlEditorWidget(
                key: _editorKey,
                initialContent: '<h1>Welcome!</h1><p>Start editing...</p>',
                onContentChanged: (html) {
                  setState(() {
                    _currentHtml = html;
                  });
                  print('HTML changed: $html');
                },
                height: 500,
              ),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                // Set new content programmatically
                _editorKey.currentState?.setContent(
                  '<h2>New Content</h2><p>This was set programmatically!</p>'
                );
              },
              child: Text('Set Sample Content'),
            ),
          ],
        ),
      ),
    );
  }
}