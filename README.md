# Mise · SwiftUI

A native SwiftUI conversion of `Try Limhai - Mise Prototype.html`.

The app includes searchable recipe cards with category filters, shared favorites,
recipe details with serving adjustments, recipe creation, weekly meal planning
with drag and drop, a grouped shopping checklist, and step-by-step cooking with
pause/resume timers. Recipes, favorites, planned servings, and shopping checkmarks
are saved locally using UserDefaults. The eight original recipe photos and recipe
data are bundled, so browsing works offline.

Requires iOS 17 or later. This repository uses SwiftPM and xtool.

```sh
xtool dev build
xtool dev run
```

On Linux systems where AppImage FUSE mounting is unavailable:

```sh
APPIMAGE_EXTRACT_AND_RUN=1 xtool dev build
```

The build produces `xtool/HelloSwiftUI.app`. Building does not install or launch
it on a device. Cooking timers use elapsed wall-clock time while their screen is
open; this version does not schedule background notifications.

The HTML's surrounding presentation canvas, device mockup, and flow map are
excluded from the native app. Headings use the system serif font in place of the
prototype's web font.
# 001-TRY-LIMHAI-SwiftUI-Practice
