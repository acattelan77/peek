---
name: verify
description: Verify Peek on a Mac with fictional calendars and isolated demo settings.
---

# Verify Peek on a Mac

Use a clean local macOS account without signed-in calendar or Contacts
accounts. Start with the test installer from the exact commit under review.
Quit any running copy before launching the installed app:

```bash
PEEK_DEMO=1 /Applications/Peek.app/Contents/MacOS/Peek
```

Open the popover and find the next fictional meeting. Inspect its day agenda,
meeting details, context-file brief and discreet mode. Wait for the two-minute
card and start alert. Open all Preferences pages. Relaunch the app to reset
the fixture times.

For a UI change, capture the same fictional state and candidate on light and
dark macOS appearances. On Mac, use a 1280-point-or-wider display and repeat
with approximately 390 points of unobstructed horizontal space near the
anchor. Also check a crowded or notched menu bar and an external display
when available. Exercise VoiceOver, keyboard-only navigation, visible focus,
Increased Contrast, and Reduce Motion. Record system version, display,
appearance, locale, scenario and outcome alongside each screenshot. Compare
with the approved design reference in [Design system](../../../docs/DESIGN_SYSTEM.md).
Keep the first approved captures as references for later visual comparison.

Demo mode uses isolated settings; it does not use a cloud API key, Contacts,
a live context folder, external links, or login-item changes. By default it
leaves the system notification queue alone. On the clean test account only,
repeat the launch with `PEEK_DEMO_NOTIFICATIONS=1` also set if checking
notification permission and delivery. Quit Peek when finished.

Demo does not prove real EventKit access, a join action, Contacts matching,
headless export, or signing. For those checks, relaunch without demo in
the clean test account, add fictional events to Calendar, and follow the
[Mac checklist](../../../docs/MAC_CHECKS.md). Use a test meeting link and
defer any real cloud credentials to owner-approved release verification.
