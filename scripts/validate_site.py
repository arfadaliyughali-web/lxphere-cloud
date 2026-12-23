from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import urlsplit
import subprocess, tempfile, sys, re

ROOT = Path(__file__).resolve().parents[1]
errors = []

class Checker(HTMLParser):
    def __init__(self, path):
        super().__init__(convert_charrefs=True)
        self.path = path
        self.inline = []
        self._script = None
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        for attr in ("href", "src"):
            value = attrs.get(attr)
            if not value or value.startswith(("#", "data:", "mailto:", "tel:", "javascript:")):
                continue
            parsed = urlsplit(value)
            if parsed.scheme or parsed.netloc:
                continue
            target = (self.path.parent / parsed.path).resolve()
            if not target.exists():
                errors.append(f"{self.path.relative_to(ROOT)}: missing local {attr} target: {value}")
        if tag.lower() == "script" and not attrs.get("src"):
            self._script = []
    def handle_data(self, data):
        if self._script is not None:
            self._script.append(data)
    def handle_endtag(self, tag):
        if tag.lower() == "script" and self._script is not None:
            code = "".join(self._script).strip()
            if code:
                self.inline.append(code)
            self._script = None

for page in ROOT.rglob("*.html"):
    if ".git" in page.parts:
        continue
    checker = Checker(page)
    try:
        source = page.read_text(encoding="utf-8")
        checker.feed(source)
        if not re.search(r"<title\\b[^>]*>.*?</title>", source, re.I | re.S):
            errors.append(f"{page.relative_to(ROOT)}: missing document title")
        if not re.search(r'<meta\\s+name=["\\']viewport["\\']', source, re.I):
            errors.append(f"{page.relative_to(ROOT)}: missing responsive viewport metadata")
        if not re.search(r'<link[^>]+href=["\\']style\\.css["\\']', source, re.I):
            errors.append(f"{page.relative_to(ROOT)}: shared design system stylesheet is not linked")
    except Exception as exc:
        errors.append(f"{page.relative_to(ROOT)}: HTML parse/read error: {exc}")
        continue
    for index, code in enumerate(checker.inline, 1):
        with tempfile.NamedTemporaryFile("w", suffix=".js", encoding="utf-8") as temp:
            temp.write(code)
            temp.flush()
            result = subprocess.run(["node", "--check", temp.name], capture_output=True, text=True)
        if result.returncode:
            errors.append(f"{page.relative_to(ROOT)} inline script {index}: {result.stderr.strip()}")

if not (ROOT / "style.css").is_file() or (ROOT / "style.css").stat().st_size < 100:
    errors.append("style.css: shared design system is missing or unexpectedly empty")

if errors:
    print("\n".join(errors))
    sys.exit(1)
print("LXPHERE Cloud site checks passed: local links/assets exist and inline JavaScript parses.")
