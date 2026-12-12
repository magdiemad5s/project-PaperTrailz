"""Make a second digital rendering for local tests when there is no printer or camera."""
from pathlib import Path
from playwright.sync_api import sync_playwright
import base64
import shutil
import sys

src = Path(sys.argv[1]).resolve()
dst = Path(sys.argv[2])
if dst.exists():
    raise FileExistsError(dst)
with sync_playwright() as p:
    browser = p.chromium.launch(executable_path=shutil.which('chromium') or None)
    page = browser.new_page(viewport={'width': 1070, 'height': 1400})
    page.set_content("<body></body>")
    page.evaluate("(data)=>window.art=data", "data:image/png;base64,"+base64.b64encode(src.read_bytes()).decode())
    page.evaluate("""() => {
      const poster = document.createElement('img');
      poster.src = window.art;
      document.body.replaceChildren(poster);
      document.body.style = 'margin:0;background:#ddd9cc;display:grid;place-items:center;height:100vh;perspective:2200px';
      poster.style = 'width:836px;transform:rotateZ(-4deg) rotateY(7deg);box-shadow:12px 16px 42px #23190b40';
    }""")
    page.locator('img').evaluate('(e)=>e.decode()')
    page.screenshot(path=str(dst), type='jpeg', quality=89)
    browser.close()
