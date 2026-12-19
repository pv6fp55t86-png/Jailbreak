NYXIAN BOOT CONFIGURATION UI
This version recreates the supplied boot-menu screenshot as a static-style interactive menu.
Controls:
- Hardware Volume Up: move selection up.
- Hardware Volume Down: move selection down.
- Quick press of Up and Down in sequence (within about 1 second): select/toggle highlighted item.
iOS does not provide ordinary apps a true simultaneous volume-button event. This uses volume-change observation as an approximation and may change the device volume.
The included GitHub Actions workflow produces an unsigned IPA; signing is required before installation.
