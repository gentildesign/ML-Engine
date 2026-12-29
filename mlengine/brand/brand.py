"""Turns a clean Godot source tree into ML Engine: names, logo, colours. Run again on each new Godot version.
python3 brand.py <source folder>. Copyright notices, credits and license texts of Godot are left as they are."""
import re, sys, glob, shutil, os
import polib
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__)); root = sys.argv[1]; p = lambda *a: os.path.join(root, *a)
NAME, SHORT = 'ML Engine', 'mlengine'
KEEP = re.compile(r'contributors|relies on a number|community|Thank you for choosing|Support Godot|Godot Physics|Godot [23]\b|Godot 3\.x|online documentation|TODOConverter|Godot 4\b(?!\.)|godotengine|project\.godot', re.I)
swap = lambda s: s if KEEP.search(s) else re.sub(r'\bGodot(?: Engine)?\b', NAME, s)
read = lambda f: open(f, encoding='utf-8').read()
def write(f, s): open(f, 'w', encoding='utf-8', newline='\n').write(s)

v = read(p('version.py')); v = re.sub(r'(?m)^short_name = .*', f'short_name = "{SHORT}"', v); v = re.sub(r'(?m)^name = .*', f'name = "{NAME}"', v); write(p('version.py'), v)
# Sentences shown in the editor, in the code and in every translation
changed, lit = set(), re.compile(r'(TTRC?N?\(\s*(?:U)?)((?:"(?:[^"\\]|\\.)*"\s*)+)')
for f in glob.glob(p('editor', '**', '*.cpp'), recursive=True) + glob.glob(p('editor', '**', '*.h'), recursive=True):
    s = read(f)
    def one(m):
        t = swap(m[2])
        if t != m[2]: changed.add(''.join(re.findall(r'"((?:[^"\\]|\\.)*)"', m[2])).encode().decode('unicode_escape').encode('latin1', 'ignore').decode('utf-8', 'ignore') if m[2].isascii() else m[2].strip().strip('"'))
        return m[1] + t
    t = lit.sub(one, s)
    if t != s: write(f, t)
print(len(changed), 'sentences renamed'); done = 0
for f in glob.glob(p('editor', 'translations', 'editor', '*.po')):
    po = polib.pofile(f, wrapwidth=0); hit = 0
    for e in po:
        if e.msgid in changed: e.msgid = swap(e.msgid); e.msgstr = re.sub(r'Godot(?: Engine)?', NAME, e.msgstr); hit += 1
    if hit: po.save(f); done += hit
print(done, 'translations renamed')
# Colours: midnight blue and sky blue
f = p('editor', 'themes', 'editor_theme_manager.cpp'); s = read(f)
s, n = re.subn(r'(\} else \{ // Default\s+preset_accent_color = )Color\([^)]*\);(\s+preset_base_color = )Color\([^)]*\);', r'\1Color(0.431, 0.776, 1.0);\2Color(0.078, 0.125, 0.231);', s); assert n == 1 or 'Color(0.431, 0.776' in s; write(f, s)
f = p('main', 'main_builders.py'); s = read(f); s, n = re.subn(r'boot_splash_bg_color = Color\([^)]*\)', 'boot_splash_bg_color = Color(0.039, 0.082, 0.188)', s); assert n == 1; write(f, s)
# Pictures
for a, b in [('app_icon.png', 'main/app_icon.png'), ('splash.png', 'main/splash.png'), ('Godot.svg', 'editor/icons/Godot.svg'), ('mono.svg', 'editor/icons/GodotMonochrome.svg'), ('Godot.svg', 'editor/icons/GodotFile.svg'), ('Logo.svg', 'editor/icons/Logo.svg'), ('TitleBarLogo.svg', 'editor/icons/TitleBarLogo.svg'), ('icon.svg', 'editor/icons/DefaultProjectIcon.svg'), ('icon.svg', 'misc/logo/icon.svg'), ('Logo.svg', 'misc/logo/logo.svg'), ('Logo.svg', 'misc/dist/html/logo.svg')]: shutil.copy(os.path.join(here, a), p(b))
im = Image.open(os.path.join(here, 'icon_256.png')).convert('RGBA')
for n in ('godot.ico', 'godot_console.ico'): im.save(p('platform', 'windows', n), sizes=[(k, k) for k in (16, 32, 48, 64, 128, 256)])
print('ok')
