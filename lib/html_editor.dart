import 'dart:html' as html;
import 'dart:ui' as ui;
// ignore: avoid_web_libraries_in_flutter
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class HtmlEditorWidget extends StatefulWidget {
  final String initialContent;
  final Function(String)? onContentChanged;
  final double height;
  final HtmlEditorController? controller;

  const HtmlEditorWidget({
    Key? key,
    this.initialContent = '',
    this.onContentChanged,
    this.height = 400,
    this.controller,
  }) : super(key: key);

  @override
  State<HtmlEditorWidget> createState() => _HtmlEditorWidgetState();
}

class HtmlEditorController {
  _HtmlEditorWidgetState? _state;
  
  void setContent(String htmlContent) {
    _state?.setContent(htmlContent);
  }
  
  void getContent(Function(String) callback) {
    _state?.getContent(callback);
  }
}

class _HtmlEditorWidgetState extends State<HtmlEditorWidget> {
  final String _viewId = 'html-editor-${DateTime.now().millisecondsSinceEpoch}';
  late html.IFrameElement _iFrame;

  @override
  void initState() {
    super.initState();
    widget.controller?._state = this;
    _registerViewFactory();
  }

  @override
  void dispose() {
    widget.controller?._state = null;
    super.dispose();
  }

  void _registerViewFactory() {
    ui_web.platformViewRegistry.registerViewFactory(
      _viewId,
      (int viewId) {
        _iFrame = html.IFrameElement()
          ..style.border = 'none'
          ..style.width = '100%'
          ..style.height = '100%'
          ..srcdoc = _getHtmlContent();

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
      border-radius: 6px;
      padding: 8px 12px;
      cursor: pointer;
      font-size: 14px;
      color: #495057;
      transition: all 0.15s ease-in-out;
      font-weight: 500;
      min-width: 36px;
      min-height: 36px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      user-select: none;
    }
    
    .toolbar button:hover {
      background: #e9ecef;
      border-color: #adb5bd;
      transform: translateY(-1px);
      box-shadow: 0 2px 4px rgba(0,0,0,0.1);
    }
    
    .toolbar button:active {
      transform: translateY(0);
      box-shadow: 0 1px 2px rgba(0,0,0,0.1);
    }
    
    .toolbar button.active {
      background: #007bff;
      color: white;
      border-color: #007bff;
      box-shadow: 0 2px 4px rgba(0,123,255,0.3);
    }
    
    .toolbar button.active:hover {
      background: #0056b3;
      border-color: #0056b3;
      transform: translateY(-1px);
    }
    
    .toolbar button:focus {
      outline: 2px solid #007bff;
      outline-offset: 2px;
    }
    
    .toolbar button:disabled {
      opacity: 0.5;
      cursor: not-allowed;
      transform: none;
      box-shadow: none;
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
      <button id="bold-btn" onclick="toggleBold()" title="Bold (Ctrl+B)">B</button>
      <button id="italic-btn" onclick="toggleItalic()" title="Italic (Ctrl+I)">I</button>
      <button id="underline-btn" onclick="toggleUnderline()" title="Underline (Ctrl+U)">U</button>
      <button id="strike-btn" onclick="toggleStrike()" title="Strikethrough">S</button>
      <div class="separator"></div>
      <button id="h1-btn" onclick="setHeading(1)" title="Heading 1 (Ctrl+1)">H1</button>
      <button id="h2-btn" onclick="setHeading(2)" title="Heading 2 (Ctrl+2)">H2</button>
      <button id="h3-btn" onclick="setHeading(3)" title="Heading 3 (Ctrl+3)">H3</button>
      <button id="p-btn" onclick="setParagraph()" title="Paragraph (Ctrl+0)">P</button>
      <div class="separator"></div>
      <button id="bullet-list-btn" onclick="toggleBulletList()" title="Bullet List (Ctrl+Shift+8)">• List</button>
      <button id="ordered-list-btn" onclick="toggleOrderedList()" title="Ordered List (Ctrl+Shift+7)">1. List</button>
      <button id="blockquote-btn" onclick="toggleBlockquote()" title="Blockquote">" Quote</button>
      <button id="code-block-btn" onclick="toggleCodeBlock()" title="Code Block">&lt;/&gt;</button>
      <div class="separator"></div>
      <button onclick="insertLink()" title="Insert Link (Ctrl+K)">🔗</button>
      <button onclick="insertHorizontalRule()" title="Horizontal Rule">—</button>
      <div class="separator"></div>
      <button onclick="undo()" title="Undo (Ctrl+Z)">↶</button>
      <button onclick="redo()" title="Redo (Ctrl+Y)">↷</button>
    </div>
    <div class="editor-content">
      <div id="editor"></div>
    </div>
  </div>

  <script type="module">
    import { Editor } from 'https://esm.sh/@tiptap/core@2.1.13';
    import StarterKit from 'https://esm.sh/@tiptap/starter-kit@2.1.13';
    import Underline from 'https://esm.sh/@tiptap/extension-underline@2.1.13';
    import Link from 'https://esm.sh/@tiptap/extension-link@2.1.13';

    let editor;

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
          const html = editor.getHTML();
          window.parent.postMessage({
            type: 'contentChanged',
            content: html
          }, '*');
          updateButtonStates();
        },
        onSelectionUpdate: ({ editor }) => {
          updateButtonStates();
        }
      });

      window.editor = editor;

      window.parent.postMessage({
        type: 'editorReady'
      }, '*');
    }

    // Update button active states
    function updateButtonStates() {
      if (!editor) return;
      
      // Text formatting buttons
      updateButtonState('bold-btn', editor.isActive('bold'));
      updateButtonState('italic-btn', editor.isActive('italic'));
      updateButtonState('underline-btn', editor.isActive('underline'));
      updateButtonState('strike-btn', editor.isActive('strike'));
      
      // Heading buttons
      updateButtonState('h1-btn', editor.isActive('heading', { level: 1 }));
      updateButtonState('h2-btn', editor.isActive('heading', { level: 2 }));
      updateButtonState('h3-btn', editor.isActive('heading', { level: 3 }));
      updateButtonState('p-btn', editor.isActive('paragraph'));
      
      // List buttons
      updateButtonState('bullet-list-btn', editor.isActive('bulletList'));
      updateButtonState('ordered-list-btn', editor.isActive('orderedList'));
      updateButtonState('blockquote-btn', editor.isActive('blockquote'));
      updateButtonState('code-block-btn', editor.isActive('codeBlock'));
    }
    
    function updateButtonState(buttonId, isActive) {
      const button = document.getElementById(buttonId);
      if (button) {
        if (isActive) {
          button.classList.add('active');
        } else {
          button.classList.remove('active');
        }
      }
    }
    
    function executeCommand(command) {
      try {
        if (editor) {
          command();
          updateButtonStates();
        }
      } catch (error) {
        console.error('Editor command failed:', error);
      }
    }

    window.toggleBold = () => executeCommand(() => editor.chain().focus().toggleBold().run());
    window.toggleItalic = () => executeCommand(() => editor.chain().focus().toggleItalic().run());
    window.toggleUnderline = () => executeCommand(() => editor.chain().focus().toggleUnderline().run());
    window.toggleStrike = () => executeCommand(() => editor.chain().focus().toggleStrike().run());
    window.setHeading = (level) => executeCommand(() => editor.chain().focus().toggleHeading({ level }).run());
    window.setParagraph = () => executeCommand(() => editor.chain().focus().setParagraph().run());
    window.toggleBulletList = () => executeCommand(() => editor.chain().focus().toggleBulletList().run());
    window.toggleOrderedList = () => executeCommand(() => editor.chain().focus().toggleOrderedList().run());
    window.toggleBlockquote = () => executeCommand(() => editor.chain().focus().toggleBlockquote().run());
    window.toggleCodeBlock = () => executeCommand(() => editor.chain().focus().toggleCodeBlock().run());
    window.insertHorizontalRule = () => executeCommand(() => editor.chain().focus().setHorizontalRule().run());
    window.undo = () => executeCommand(() => editor.chain().focus().undo().run());
    window.redo = () => executeCommand(() => editor.chain().focus().redo().run());
    
    window.insertLink = () => {
      try {
        const url = prompt('Enter URL (e.g., https://example.com):');
        if (url && url.trim()) {
          let finalUrl = url.trim();
          // Add https:// if no protocol specified
          if (!finalUrl.startsWith('http://') && !finalUrl.startsWith('https://')) {
            finalUrl = 'https://' + finalUrl;
          }
          
          // Validate URL format
          try {
            new URL(finalUrl);
            executeCommand(() => editor.chain().focus().setLink({ href: finalUrl }).run());
          } catch (error) {
            alert('Please enter a valid URL');
          }
        }
      } catch (error) {
        console.error('Failed to insert link:', error);
      }
    };

    // Add keyboard shortcuts
    document.addEventListener('keydown', (event) => {
      if (!editor) return;
      
      const { ctrlKey, metaKey, shiftKey, key } = event;
      const modifierKey = ctrlKey || metaKey;
      
      if (modifierKey) {
        switch (key) {
          case 'b':
            event.preventDefault();
            window.toggleBold();
            break;
          case 'i':
            event.preventDefault();
            window.toggleItalic();
            break;
          case 'u':
            event.preventDefault();
            window.toggleUnderline();
            break;
          case 'k':
            event.preventDefault();
            window.insertLink();
            break;
          case 'z':
            if (shiftKey) {
              event.preventDefault();
              window.redo();
            } else {
              event.preventDefault();
              window.undo();
            }
            break;
          case 'y':
            event.preventDefault();
            window.redo();
            break;
          case '1':
            event.preventDefault();
            window.setHeading(1);
            break;
          case '2':
            event.preventDefault();
            window.setHeading(2);
            break;
          case '3':
            event.preventDefault();
            window.setHeading(3);
            break;
          case '0':
            event.preventDefault();
            window.setParagraph();
            break;
          case '7':
            if (shiftKey) {
              event.preventDefault();
              window.toggleOrderedList();
            }
            break;
          case '8':
            if (shiftKey) {
              event.preventDefault();
              window.toggleBulletList();
            }
            break;
        }
      }
    });

    window.addEventListener('message', (event) => {
      if (event.data.type === 'setContent') {
        editor?.commands.setContent(event.data.content);
        updateButtonStates();
      } else if (event.data.type === 'getContent') {
        const html = editor?.getHTML() || '';
        window.parent.postMessage({
          type: 'contentResponse',
          content: html
        }, '*');
      }
    });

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
    html.window.addEventListener('message', (event) {
      final messageEvent = event as html.MessageEvent;
      final data = messageEvent.data as Map;
      
      if (data['type'] == 'contentChanged') {
        final content = data['content'] as String;
        widget.onContentChanged?.call(content);
      } else if (data['type'] == 'editorReady') {
        if (widget.initialContent.isNotEmpty) {
          setContent(widget.initialContent);
        }
      }
    });
  }

  void setContent(String htmlContent) {
    _sendMessage({
      'type': 'setContent',
      'content': htmlContent,
    });
  }

  void getContent(Function(String) callback) {
    html.window.addEventListener('message', (event) {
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