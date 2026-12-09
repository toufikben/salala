"""Print the center of the UI node whose text/content-desc matches, or nothing.

The capture script taps by this instead of by guessed coordinates: a tap
coordinate that was not read off the current UI tree is a tap on whatever
happens to be there (the QA ledger's no-blind-taps rule, applied to filming).
"""

import re
import sys
import xml.etree.ElementTree as ET

path, needle = sys.argv[1], sys.argv[2]
root = ET.parse(path).getroot()
for node in root.iter("node"):
    if node.get("text") == needle or node.get("content-desc") == needle:
        match = re.match(r"\[(\d+),(\d+)\]\[(\d+),(\d+)\]", node.get("bounds") or "")
        if match:
            x1, y1, x2, y2 = (int(match.group(i)) for i in range(1, 5))
            print(f"{(x1 + x2) // 2} {(y1 + y2) // 2}")
        break
