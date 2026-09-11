#!/bin/sh
# Generate markdown documentation without failing build if external tools are missing
src="$1"
dst="$2"

if [ -z "$src" ] || [ -z "$dst" ]; then
    echo "Usage: $0 <source.html> <target.md>" >&2
    exit 0
fi

if [ ! -f "$src" ]; then
    echo "Notice: Source file '$src' not found; skipping markdown generation." >&2
    exit 0
fi

# Try pandoc first if installed
if command -v pandoc >/dev/null 2>&1; then
    if pandoc -f html -t gfm "$src" -o "$dst" 2>/dev/null; then
        exit 0
    fi
fi

# Try npx turndown if available
if command -v npx >/dev/null 2>&1; then
    body_tmp=$(mktemp 2>/dev/null || echo "/tmp/ffe_body_$$.html")
    if command -v python3 >/dev/null 2>&1; then
        python3 -c "
import re
with open('$src') as f:
    html = f.read()
m = re.search(r'<body[^>]*>(.*?)</body>', html, re.DOTALL | re.IGNORECASE)
body = m.group(1) if m else html
with open('$body_tmp', 'w') as f:
    f.write(body)
" 2>/dev/null
        if npx --yes turndown-cli "$body_tmp" "$dst" >/dev/null 2>&1; then
            rm -f "$body_tmp"
            exit 0
        fi
        rm -f "$body_tmp"
    fi
fi

# Try built-in python converter
case "$0" in
    */*) script_dir="${0%/*}" ;;
    *) script_dir="." ;;
esac

if command -v python3 >/dev/null 2>&1 && [ -f "$script_dir/html2md.py" ]; then
    if python3 "$script_dir/html2md.py" "$src" "$dst" 2>/dev/null; then
        exit 0
    fi
fi

# Fallback: do not break the build
echo "Notice: No markdown converter available (pandoc, npx, or python3); skipping markdown generation." >&2
if [ ! -f "$dst" ]; then
    : > "$dst" 2>/dev/null || true
fi
exit 0
