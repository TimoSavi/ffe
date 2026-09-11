#!/usr/bin/env python3
"""
Simple zero-dependency HTML to Markdown converter using Python standard library.
Handles headers, code blocks, tables, lists, links, blockquotes, bold/italic.
"""
import sys
import re
from html.parser import HTMLParser

class HTMLToMarkdown(HTMLParser):
    def __init__(self):
        super().__init__()
        self.output = []
        self.tag_stack = []
        self.in_head = False
        self.in_pre = False
        self.in_code = False
        self.list_depth = 0
        self.list_type = []  # 'ul' or 'ol'
        self.ol_counter = []
        self.href = None
        self.link_text = []

    def handle_starttag(self, tag, attrs):
        self.tag_stack.append(tag)
        attrs_dict = dict(attrs)

        if tag == 'head' or tag == 'style' or tag == 'script':
            self.in_head = True
        elif self.in_head:
            return
        elif tag in ('h1', 'h2', 'h3', 'h4', 'h5', 'h6'):
            level = int(tag[1])
            self.output.append(f"\n\n{'#' * level} ")
        elif tag == 'p':
            self.output.append("\n\n")
        elif tag == 'br':
            self.output.append("\n")
        elif tag == 'hr':
            self.output.append("\n\n---\n\n")
        elif tag == 'pre':
            self.in_pre = True
            self.output.append("\n\n```\n")
        elif tag == 'code' or tag == 'kbd' or tag == 'samp':
            if not self.in_pre:
                self.output.append("`")
                self.in_code = True
        elif tag in ('strong', 'b'):
            self.output.append("**")
        elif tag in ('em', 'i', 'var'):
            self.output.append("*")
        elif tag == 'blockquote':
            self.output.append("\n\n> ")
        elif tag == 'ul':
            self.list_depth += 1
            self.list_type.append('ul')
            self.output.append("\n")
        elif tag == 'ol':
            self.list_depth += 1
            self.list_type.append('ol')
            self.ol_counter.append(1)
            self.output.append("\n")
        elif tag == 'li':
            indent = "  " * (self.list_depth - 1)
            if self.list_type and self.list_type[-1] == 'ol':
                num = self.ol_counter[-1]
                self.ol_counter[-1] += 1
                self.output.append(f"\n{indent}{num}. ")
            else:
                self.output.append(f"\n{indent}- ")
        elif tag == 'a':
            self.href = attrs_dict.get('href')
            self.link_text = []

    def handle_endtag(self, tag):
        if self.tag_stack and self.tag_stack[-1] == tag:
            self.tag_stack.pop()

        if tag == 'head' or tag == 'style' or tag == 'script':
            self.in_head = False
            return
        elif self.in_head:
            return

        if tag in ('h1', 'h2', 'h3', 'h4', 'h5', 'h6'):
            self.output.append("\n\n")
        elif tag == 'pre':
            self.in_pre = False
            self.output.append("\n```\n\n")
        elif tag == 'code' or tag == 'kbd' or tag == 'samp':
            if not self.in_pre:
                self.output.append("`")
                self.in_code = False
        elif tag in ('strong', 'b'):
            self.output.append("**")
        elif tag in ('em', 'i', 'var'):
            self.output.append("*")
        elif tag == 'ul':
            if self.list_depth > 0:
                self.list_depth -= 1
                self.list_type.pop()
            self.output.append("\n")
        elif tag == 'ol':
            if self.list_depth > 0:
                self.list_depth -= 1
                self.list_type.pop()
                self.ol_counter.pop()
            self.output.append("\n")
        elif tag == 'a':
            if self.href:
                text = "".join(self.link_text).strip()
                if not text:
                    text = self.href
                # If internal anchor or external link
                self.output.append(f"[{text}]({self.href})")
            self.href = None
            self.link_text = []

    def handle_data(self, data):
        if self.in_head:
            return
        if self.href is not None:
            self.link_text.append(data)
            return
        if self.in_pre:
            self.output.append(data)
        else:
            self.output.append(data)

    def get_markdown(self):
        text = "".join(self.output)
        # Collapse excessive blank lines
        text = re.sub(r'\n{3,}', '\n\n', text)
        return text.strip() + "\n"

def main():
    if len(sys.argv) < 3:
        print(f"Usage: {sys.argv[0]} <input.html> <output.md>", file=sys.stderr)
        sys.exit(1)
    
    with open(sys.argv[1], 'r', encoding='utf-8', errors='ignore') as f:
        html = f.read()

    # Strip head to ignore meta/css
    m = re.search(r'<body[^>]*>(.*?)</body>', html, re.DOTALL | re.IGNORECASE)
    body = m.group(1) if m else html

    parser = HTMLToMarkdown()
    parser.feed(body)
    md = parser.get_markdown()

    with open(sys.argv[2], 'w', encoding='utf-8') as f:
        f.write(md)

if __name__ == '__main__':
    main()
