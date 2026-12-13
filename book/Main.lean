import VersoManual
import FPLean

open Verso.Genre Manual
open Verso Code External

/-- Marks every page as Arabic, right-to-left. -/
def rtlSetup := html%{
    <script>{.raw "document.documentElement.lang='ar';document.documentElement.dir='rtl';"}</script>
  }

/-- Loads the right-to-left stylesheet. `extraCss` takes CSS text, not a path, so a link is used. -/
def rtlCss := html%{
    <link rel="stylesheet" href="/static/rtl.css"/>
  }

/-- Colours glossary terms from `static/term-status.js` (exported from the glossary app):
green when chosen, red otherwise. The tooltip shows the English term and its status.
A red term (not yet chosen) also shows its English origin in parentheses, the first time it
appears in a page's text (headings and links are skipped), and the first time it appears in each
table of contents (headings carry `{term}` tags for this); later occurrences are Arabic only.
Once the term is chosen in the app, the English reminder disappears by itself. -/
def termStatus := html%{
    <script src="/static/term-status.js"></script>
  }

def termColours := html%{
    <script>{.raw r#"
      document.addEventListener('DOMContentLoaded', function () {
        var status = window.TERM_STATUS || {};
        var seen = {};
        document.querySelectorAll('.ar-term').forEach(function (el) {
          var key = (el.dataset.term || '').trim();
          var en = key.toLowerCase();
          var s = status[en];
          if (s && s.s === 'green') {
            el.classList.add('term-green');
            el.title = en + ' — معتمد (القائمة الخضراء)';
            return;
          } else if (s) {
            el.title = en + ' — غير معتمد' + (s.todo ? ' (القائمة الحمراء)' : '');
          } else {
            el.classList.add('term-missing');
            el.title = en + ' — غير موجود في قاعدة المصطلحات';
          }
          // English reminder: first occurrence in the page's text, and first occurrence in
          // each table of contents (the side table and the section lists in the page)
          var toc = el.closest('#toc, .section-toc');
          var scope;
          if (toc) {
            scope = toc.__termSeen || (toc.__termSeen = {});
          } else if (el.closest('h1, h2, h3, h4, h5, h6, a, nav, header')) {
            return;
          } else {
            scope = seen;
          }
          if (scope[en]) return;
          scope[en] = true;
          var label = key.replace(/\s*\([^)]*\)\s*$/, '');
          var note = document.createElement('span');
          note.className = 'term-en';
          note.append(' (');
          var b = document.createElement('bdi');
          b.dir = 'ltr';
          b.textContent = label;
          note.append(b, ')');
          el.append(note);
        });
      });
    "#}</script>
  }


/-- Dark mode and header layout. The theme is set before the page is drawn (saved choice, else
the system setting); a button in the header switches it. The search placeholder is in Arabic. -/
def darkMode := html%{
    <link rel="stylesheet" href="/static/dark.css"/>
    <script>{.raw r#"
      (function () {
        var saved = localStorage.getItem('theme');
        var dark = saved ? saved === 'dark' : window.matchMedia('(prefers-color-scheme: dark)').matches;
        document.documentElement.dataset.theme = dark ? 'dark' : 'light';
        function label(b) {
          var d = document.documentElement.dataset.theme === 'dark';
          b.textContent = d ? '☀' : '☾';
          b.title = d ? 'الوضع الفاتح' : 'الوضع الداكن';
          b.setAttribute('aria-label', b.title);
        }
        document.addEventListener('DOMContentLoaded', function () {
          var header = document.querySelector('header');
          if (!header) return;
          var b = document.createElement('button');
          b.id = 'theme-toggle';
          b.type = 'button';
          label(b);
          b.addEventListener('click', function () {
            var d = document.documentElement.dataset.theme !== 'dark';
            document.documentElement.dataset.theme = d ? 'dark' : 'light';
            localStorage.setItem('theme', d ? 'dark' : 'light');
            label(b);
          });
          header.append(b);
        });
        window.addEventListener('load', function () {
          setTimeout(function () {
            var s = document.querySelector('#search-wrapper .cb_edit');
            if (s) { s.setAttribute('placeholder', 'ابحث…'); s.setAttribute('aria-label', 'بحث'); }
          }, 0);
        });
        // Arabic labels for the interface text that Verso writes in English
        document.addEventListener('DOMContentLoaded', function () {
          var labels = {
            'Contents': 'المحتويات',
            'Table of Contents': 'جدول المحتويات',
            'Source Code': 'شفرة المصدر',
            'Report Issues': 'الإبلاغ عن المشكلات'
          };
          document.querySelectorAll('h2, .toggle-split-toc + span, nav span, #meta-links a').forEach(function (e) {
            var t = e.textContent.trim();
            if (e.children.length === 0 && labels.hasOwnProperty(t)) e.textContent = labels[t];
          });
          document.querySelectorAll('[title="Permalink"]').forEach(function (e) {
            e.setAttribute('title', 'رابط دائم');
          });
        });
      })();
    "#}</script>
  }

def config : RenderConfig where
  emitTeX := false
  emitHtmlSingle := .no
  emitHtmlMulti := .immediately
  htmlDepth := 2
  extraFiles := [("static", "static")]
  extraCss := [
    "/static/theme.css",
    "/static/fonts/source-serif/source-serif-text.css",
    "/static/fonts/source-code-pro/source-code-pro.css",
    "/static/fonts/source-sans/source-sans-3.css",
    "/static/fonts/noto-sans-mono/noto-sans-mono.css"
  ]
  extraHead := #[rtlSetup, rtlCss, termStatus, termColours, darkMode]
  logo := some "/static/lean_logo.svg"
  sourceLink := some "https://github.com/elhadiq/fp-lean-ar"
  issueLink := some "https://github.com/elhadiq/fp-lean-ar/issues"

/--
A script for redirecting a page to its canonical URL.

The Web host rewrites URLs to recover from 404s, so a URL like `monads.html` matches
`Monads/index.html` on disk and that content is served, which breaks relative URLs. This script
sends such a rewritten URL to the page's canonical address.

`canonical` is the page's path relative to the root of the generated site, ending in a slash. A URL
whose final segments reach the page by another route is rewritten to `canonical`: it may name the
page as a file ending in `.html` or `/index.html`, spell those segments in another case, or omit the
trailing slash. Any other URL is left alone.
-/
private def canonicalRedirectScript (canonical : String) : String :=
r#"<script>
(function () {
  const canonical = "# ++ canonical.quote ++ r#";
  const loc = window.location;
  const path = loc.pathname;

  // Normalize the path by which the page was accessed to the directory form
  // that canonical URLs use
  let dir = path;
  if (dir.endsWith("/index.html")) {
    dir = dir.slice(0, -"index.html".length);
  } else if (dir.endsWith(".html")) {
    dir = dir.slice(0, -".html".length) + "/";
  } else if (!dir.endsWith("/")) {
    dir = dir + "/";
  }

  // The prefix depends on where the site is served from, so compare only the
  // final segments, modulo case. Leave any other URL as it is.
  if (dir.slice(-canonical.length).toLowerCase() !== canonical.toLowerCase()) return;

  // The final segments did match, so redirect to the correct location,
  // taking into account that we might be served from a different root.
  const target = dir.slice(0, -canonical.length) + canonical;
  if (target !== path) {
    loc.replace(target + loc.search + loc.hash);
  }
})();
</script>"#

/--
Adds the canonical-URL redirect to every page in a generated site.

A host that serves a page from a URL other than the one it was generated for leaves the page's
`base` element pointing at the wrong directory, so its stylesheets, scripts, and links resolve
against the wrong prefix. The script goes first in the `head`, ahead of those references.

The page's own path is the part that varies, so each page gets its own copy of the script.
-/
private partial def addCanonicalRedirects (dir : System.FilePath) (canonical : String) : IO Unit := do
  let page := dir / "index.html"
  if !canonical.isEmpty && (← page.pathExists) then
    let html ← IO.FS.readFile page
    IO.FS.writeFile page <| html.replace "<head>" ("<head>" ++ canonicalRedirectScript canonical)
  for entry in ← dir.readDir do
    if ← entry.path.isDir then
      addCanonicalRedirects entry.path (canonical ++ entry.fileName ++ "/")

open Verso.Genre.Manual in
private def canonicalRedirects : ExtraStep := fun mode config _ _ =>
  match mode with
  | .multi => addCanonicalRedirects (config.destination / "html-multi") ""
  | .single => pure ()

def main := manualMain (%doc FPLean) (config := config) (extraSteps := [canonicalRedirects])
