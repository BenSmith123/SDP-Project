#!/usr/bin/env python3
"""Make a YYC-staged GameMaker iOS Xcode project build from the Xcode GUI (Run / Archive).

Igor's YYC staging applies the C++ prefix header (Game/pch.hpp) to every source, so
the extensions' Objective-C .m files fail with "unknown type name 'class'", and it
drops the haptics extension's CoreHaptics link. run-ios.sh --device fixed both on
its xcodebuild command line; a GUI archive never sees those flags, so bake them into
the app target's build configurations instead.

usage: patch_yyc_xcodeproj.py <path/to/project.pbxproj>
"""
import re, sys
from pathlib import Path

p = Path(sys.argv[1])
s = p.read_text()
blocks = list(re.finditer(r"buildSettings = \{(.*?)\n\t\t\t\};", s, re.S))
out, last, patched = [], 0, 0
for m in blocks:
    body = m.group(1)
    if "GCC_PREFIX_HEADER" not in body:  # only the app target's configs use the C++ pch
        continue
    new = body
    if "GCC_INPUT_FILETYPE" not in new:
        new = "\n\t\t\t\tGCC_INPUT_FILETYPE = sourcecode.cpp.objcpp;" + new
    if "CoreHaptics" not in new:
        if "OTHER_LDFLAGS = (" in new:
            new = new.replace("OTHER_LDFLAGS = (", 'OTHER_LDFLAGS = (\n\t\t\t\t\t"-framework",\n\t\t\t\t\tCoreHaptics,', 1)
        else:
            new = '\n\t\t\t\tOTHER_LDFLAGS = (\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"-framework",\n\t\t\t\t\tCoreHaptics,\n\t\t\t\t);' + new
    if new != body:
        out.append(s[last:m.start(1)]); out.append(new); last = m.end(1); patched += 1
out.append(s[last:])
p.write_text("".join(out))
print(f"patched {patched} build configuration(s)")
