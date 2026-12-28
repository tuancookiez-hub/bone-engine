"""Writes the names of the phones' functions into games/package.blood, from the code itself: python phone/names.py
Only the block between the two marks is touched. Needed after a new line in android.blood, iphone.blood or the Metal lines of `Card`."""
import pathlib, re

games = pathlib.Path(__file__).resolve().parent.parent / "games"
found = set()
for file in games.glob("*.blood"):
    text = file.read_text("utf-8")
    found |= set(re.findall(r'@objc\("([^"]+)"\)', text)) | set(re.findall(r'@c_symbol\("([^"]+)"\)', text)) | set(re.findall(r'@c_fn\("([^"]+)"\)', text))
    if file.name in ("android.blood", "iphone.blood", "mac.blood", "linux.blood", "vulkan.blood"):
        found |= set(re.findall(r'^\s*(?:priv )?fn .*= "([^"]+)";', text, re.M))
package = games / "package.blood"
text = package.read_bytes().decode().replace("\r\n", "\n")
begin, end = "            // Phones, written by phone/names.py.\n", "            // End of phones.\n"
if begin in text:
    text = text[:text.index(begin)] + text[text.index(end) + len(end):]
others = set(re.findall(r'"([^"]+)"', text))
line, lines = "           ", []
for name in sorted(found - others):
    if len(line) + len(name) > 170:
        lines.append(line)
        line = "           "
    line += f' "{name}",'
lines.append(line)
at = text.index("symbols: [\n") + len("symbols: [\n")
package.write_bytes((text[:at] + begin + "\n".join(lines) + "\n" + end + text[at:]).encode())
print(len(found - others), "names for phones")
