# Plain Solitaire 0.2.1 - log (2026-12-22)
Problem: after installing 0.2.0 nothing had changed. Cause: install.sh built only when build/plainsolitaire was missing, and the 0.1.0 binary was still there.
Fix: install.sh deletes build/ and rebuilds every time; the title bar now says "Plain Solitaire 0.2.1" so the running version is visible.
Checks: rules test ok 0; source compiles. Not checked: the build on Eric's machine.
