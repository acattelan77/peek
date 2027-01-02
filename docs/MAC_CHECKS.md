# Checks on a Mac

These checks need a real Mac with the app running, so only the owner can do
them. Each section belongs to a `Shipped` item in `docs/ROADMAP.md`. Tick a box
in a pull request once the check passes; when every box of an item is ticked,
set the item to `Done` in the roadmap. A failed check becomes a bug fix with its
own roadmap ID.

Use the test installer from the latest `main` (the `Peek-test-installer`
artifact of the "Test installer" workflow) unless a section says otherwise.
Use fictional or test events where you can, and never paste real meeting
content into an issue or pull request.

For fictional data, follow the [native verify procedure](../.claude/skills/verify/SKILL.md).
It covers demo startup, fixture screenshots, clean-account system notification
testing, and which live paths still need separate verification.

Pending since: 1.6.0 to 1.17.0 (2026-11-23 to 2026-12-18). The owner has not
recorded any check as passed yet; the ticked PEEK-282 boxes are the
contributor's own checks.

## Design system v2 (1.6.0)

- [ ] Light, dark and Increased Contrast look right in the popover, Preferences,
      onboarding and the Starting now card (see "Visual QA" in
      `docs/DESIGN_SYSTEM.md`).
- [ ] The amber badge uses dark text; the critical red reads clearly.
- [ ] Reduce Motion toggled while the app runs stops and restarts the pulse.
- [ ] A row turning critical with the popover open gets its ring and dots.
- [ ] SOON and NOW tints are readable on a light menu bar.

## PEEK-201 to PEEK-204: never miss a meeting (1.7.0)

- [ ] Month view: dots on days with events; previous, next and Today; choosing a
      day shows its agenda; hiding it in Preferences works.
- [ ] A Zoom `/j/` link and a Teams link open the native app when installed, and
      the browser when the Preferences switch is off or the app is missing.
- [ ] Full-screen start alert appears over a full-screen app and on the current
      Space; Return joins, Esc dismisses, "In 1 minute" brings it back once; a
      focus block without link or attendees gets the card; Off shows nothing.
- [ ] With Peek set to Italian (System Settings > General > Language & Region >
      Applications), the popover, Preferences, onboarding and permission prompts
      show no truncation.
- [ ] `Peek --export --from 0 --to 7 --json` still classifies Zoom, Meet and Teams
      links as `join`, and any external consumer of the export still reads it.

## PEEK-211 to PEEK-213: meeting context (1.8.0)

- [ ] "Show who you're meeting": the Contacts prompt appears once, in the app
      language; a known contact shows "You're about to meet <name>, <role> at
      <company>" on the next-meeting card, the heads-up card and the full-screen
      alert; denying access leaves the switch off with a footnote.
- [ ] Zoom, Meet and Teams invitations keep only the agenda in Notes.
- [ ] A folder with a `peek-context.json` (example in ADR 0004) whose `id` comes
      from the export shows the headline, Context and people notes; Remove clears
      it; after quitting and relaunching the folder is still readable.
- [ ] Without Contacts and without a folder, a meeting shows no empty fields.

## PEEK-221 to PEEK-224: meeting brief (1.9.0)

- [ ] On a Mac without macOS 26 or Apple Intelligence, the Briefs footnote says why
      the on-device engine is unavailable.
- [ ] On macOS 26 with Apple Intelligence, a meeting with people or notes within
      15 minutes gets points labelled "Written on this Mac"; the full-screen alert
      shows up to three.
- [ ] Choosing Claude shows the consent screen with the fields; Cancel keeps "On
      this Mac"; after accepting and saving a key the field reads "Saved in your
      keychain"; "Prepare brief" gives "Written by Claude"; a wrong key shows the
      rejected-key message.
- [ ] A context file with `bullets` for an event shows them labelled "From your
      context folder", with briefs off too.
- [ ] An excluded keyword in a title gives no brief and no button.
- [ ] Editing the notes drops the old brief; turning briefs off and on clears
      generated briefs.
- [ ] The app launches on macOS 13 to 15.

## PEEK-231 to PEEK-233: join, countdown and time zones (1.10.0)

- [ ] ⌃⌥J with a Zoom or Teams meeting in the next 30 minutes opens it in the app;
      with none, the popover opens; ⌘⇧C opens the popover and does not join; with
      the join shortcut Off, ⌃⌥J does nothing.
- [ ] "Count down to meetings only" skips a lunch block before a call; the start
      alert still follows the lunch if its style allows; with nothing ahead the
      menu bar reads "No upcoming meetings".
- [ ] "Name in the menu bar: Who you're meeting" shows "8m - <name>"; the tooltip
      shows the title.
- [ ] Five world clocks appear under the header and update each minute; a city a
      day ahead shows +1; a meeting's page shows its time in each city; removing a
      city works.
- [ ] VoiceOver reads each clock as one element ("Dublin, 14:05").

## PEEK-241: Peek 2.0 mockup alignment (1.11.0)

- [ ] Compared with the approved mockup canvas in light and dark: header and month
      grid, the next-meeting card (normal, SOON, NOW), rows under Today and
      Tomorrow, a finished meeting, the meeting page (open, Escape back), the
      full-screen alert, and the four Preferences tabs.

## PEEK-242: menu-bar states and alert ladder (1.12.0)

- [ ] 20 minutes before: "Title · HH:MM" in normal text.
- [ ] From 10 minutes an amber pill "· N min"; from 2 minutes a red pulsing pill
      "Join now · Zoom" (static with Reduce Motion).
- [ ] 2 minutes before, the heads-up card shows "IN 2 MIN"; at the start the chosen
      start alert shows.
- [ ] During a meeting with nothing close: "N min left".
- [ ] With a crowded menu bar or Show = Icon only, the glyph sits inside the pill.
- [ ] A badge-only calendar gets no notification, card or start alert.
- [ ] Light and dark menu bars; Preferences > Alerts matches the canvas.

## PEEK-AUD-09: agenda refresh and footer controls

- [ ] In a clean macOS account, check initial refresh, an empty authorized
      calendar, permission denial, and recovery after granting Full Access.
- [ ] With access granted and every calendar account turned off in System
      Settings, if macOS then lists no calendars at all, the popover shows the
      error with "Try again", and the agenda returns after turning one back on
      (1.17.6).
- [ ] During that error the menu bar says "Calendar unavailable", and a reminder
      scheduled before it still arrives. Turning reminders off still stops them
      (1.17.7).
- [ ] Confirm failed refresh displays its retry action and never shows the
      success check mark. If the live store cannot be made to fail safely, use
      the fake-store integration test as evidence for that branch.
- [ ] Check the footer with pointer and keyboard in light and dark. Confirm
      the full 24-point target activates each button and focus stays visible.

## PEEK-290: loopback links (1.17.0)

- [ ] Meeting links to `http://localhost:4242/` and `http://127.0.0.1:4242/`
      open the default browser on those addresses from the sandboxed build.
- [ ] `http://example.com` and `http://user@localhost/` links are not shown.

## PEEK-291: Remove Today’s Priorities (1.17.1)

- [ ] On upgrade with an existing context file containing today’s `day`, the
      popover has no priorities or day links, and Settings > Briefs has no
      priorities switch. Linked meeting context and its own links still appear.

## PEEK-262 to PEEK-264: meeting context refinements (1.13.0)

- [ ] A meeting’s `obsidian://` and `https://` context links open on click from
      the sandboxed build.
- [ ] A meeting with two bullets: the notification and the 2-minute card say "2 to
      prepare".
- [ ] `file://` and non-loopback `http://` links are not shown.
- [ ] A file generated two days ago shows "Context from <date>" on the meeting page;
      Preferences > Briefs shows when it was generated.

## PEEK-275: local diagnostics (1.13.1)

- [ ] `log stream --level info --predicate 'subsystem == "com.peek.app"'` shows
      `calendar`, `notifications` and `alerts` lines with no titles or names.
- [ ] Preferences > General > Diagnostics > Export… reveals
      `Peek-diagnostics-<date>-<time>.json` in the Finder, with no meeting titles,
      people or paths inside.
- [ ] After a meeting start, the exported journal has `shown kind=…` or
      `skipped … reason=…` for it.

## PEEK-271 and PEEK-272: time and notification robustness (1.14.0)

- [ ] With an event in 10 minutes, changing the time zone in System Settings keeps
      the notification at the right instant.
- [ ] Closing the lid for 5 minutes across a meeting start shows "Started N min
      ago" on opening.
- [ ] The same event on two calendars gives one notification.
- [ ] A daily recurring meeting notifies every day.

## PEEK-273: per-event control (1.15.0)

- [ ] Mute Alerts > This Event Only on a weekly meeting: bell-slash, no
      notification, card or start alert; next week's occurrence alerts.
- [ ] Hide Event on a one-off event removes it from the popover, the month's day
      list and the menu bar; Preferences > Alerts lists it; Restore brings it back.
- [ ] Hiding a whole series, then Show Event from Preferences, works.
- [ ] Ignore on the 2-minute card skips the start alert; Dismiss or Esc on the
      full-screen alert does not bring it back.
- [ ] The join shortcut skips a hidden meeting and joins a muted one.

## PEEK-274: discreet mode (1.16.0)

- [ ] ⌃⌥D hides brief, people and notes; the menu-bar glyph becomes an
      eye; pressing again restores them.
- [ ] Mirroring the display (TV, AirPlay, projector) turns discreet mode on; the
      footer eye turns it off for that session.
- [ ] With the full-screen start alert style and discreet mode on, the start shows
      the card.
- [ ] While sharing the screen in Zoom and Meet, macOS holds back Peek's
      notifications; discreet mode still needs the shortcut.

## PEEK-276: meeting page with a context-file headline (1.16.1)

- [ ] A meeting with a context-file headline keeps the event title as page title;
      Context starts with the headline in bold, capitalized.
- [ ] The Context paragraph starts with a capital letter and does not repeat the
      "What to prepare" bullets.
- [ ] A meeting without a file headline still titles itself "You're about to
      meet…".
- [ ] The full-screen start alert shows the event title as its headline.
- [ ] On the 2-minute and Starting now cards, "Join Google Meet" stays on one line.

## PEEK-282: multi-monitor popover stability (1.16.2)

- [x] On the contributor's local 1.16.2 candidate, open/close the popover on
      the previously problematic external display; no recurring jump or
      unexpected resizing was observed in the later recordings.
- [x] Keep the popover open during countdown updates: the status item remains
      live and the popup stays visually stable in the contributor's checks.
      Countdown minute rounding is consistent with the popup after the final fix.
- [x] Close and reopen the popover: a fresh anchor is acquired; the countdown
      remains live (rather than being suspended until closing).
- [ ] Explicitly test changing the connected-display arrangement while the
      popover is open; verify no stranded anchor and correct next opening.
- [ ] Confirm alert/urgency transitions, notched/crowded menu bar, and a signed
      candidate on the maintainer's target hardware.
- [ ] With the popover open, make a menu-bar item to Peek's right change width
      (for example one that shows and hides text): the popover keeps its opening
      position by design and no longer follows the icon. Decide whether that is
      acceptable.

Contributor validation was performed on a MacBook with external displays,
using temporary calendar events and an ad-hoc local build on 2026-11-26.
These checks do not replace release validation on signed builds or other
hardware configurations.

## PEEK-283: menu-bar click opens the popover (1.16.3)

- [ ] On the main Mac with the external display, a click on the icon and a click
      on the label each open the popover, on the display that was clicked; a
      second click closes it. The shortcut still works.
- [ ] With the popover open, the label keeps updating and can grow (red "soon"
      pill, a longer title) without being clipped; the popover does not move.

## PEEK-284: persistent launch line and test cleanup (1.16.4)

- [ ] Quit and reopen Peek, then
      `log show --last 5m --predicate 'subsystem == "com.peek.app"'` shows one
      `launched version=… build=…` line.
- [ ] After a local test run, `ls ~/Library/Preferences | grep com.peek.app.tests`
      prints nothing new.

## PEEK-285: settings as the popover's only page (1.16.5)

- [ ] The gear button replaces the calendar with Settings in the same popover,
      with its arrow still on the menu-bar item; no calendar shows behind it.
- [ ] Done closes the popover; the next click opens the calendar. A change made
      before closing with a click outside or Escape is kept.
- [ ] Pickers, the shortcut recorder and the context-folder chooser in Settings
      still work, and the popover does not close while they are open.

## PEEK-286: reminder scheduling without false failures (1.16.6)

- [ ] After quitting and reopening Peek, Settings > Alerts shows no "Some
      reminders could not be scheduled" message, and a reminder for a test
      event a few minutes away arrives.
- [ ] `log show --last 10m --predicate 'subsystem == "com.peek.app"' --info`
      shows no `scheduled result=failed`; if one appears, the `failed reason=…`
      line next to it names the cause.

## PEEK-AUD-10: isolated demo

- [ ] In a clean Mac account, confirm the normal demo launch can show the
      heads-up and start alerts without requesting notification authorization.
- [ ] In demo Preferences, verify the brief engine is on-device, Contacts and
      context controls are disabled, and launch at login is absent.
- [ ] In demo mode, "Open in Calendar" is disabled on the meeting page and in
      an event's context menu (1.17.5).
- [ ] Verify demo links stay in Peek. Quit and reopen normally and confirm the
      original app settings, context folder, and credentials are available.
- [ ] Capture the fictional-state accessibility and visual matrix using the
      native verify procedure. Record any differences from the approved design.

## PEEK-288: demo mode (1.16.8)

- [ ] With Peek quit, the Terminal command opens Peek with the "Demo Work",
      "Demo Personal" and "Demo Holidays" calendars and no onboarding.
- [ ] The menu bar counts down to "Renewal call with Northwind"; at 2 minutes
      the heads-up card appears and at the start the chosen alert.
- [ ] The renewal meeting page shows Ada Lovelace (CEO, Northwind) and Charles
      Babbage, the context headline, two points, "Account notes" and no
      "Insecure link".
- [ ] Muting or hiding a demo meeting, then reopening Peek normally: your own
      events and settings are unchanged.

## PEEK-292: agenda in time order (1.17.2)

- [ ] The next meeting is highlighted between the meetings before and after it,
      under its own day.
- [ ] With three or more earlier meetings today, the popover opens with the last
      two and the next one in view; scrolling up shows the others. Closing and
      opening it again returns to that position.
- [ ] A meeting in progress stays in its place with the NOW badge.

## PEEK-AUD-07: release validation (needs hardware and a clean account)

Run on a signed candidate (TestFlight or notarized DMG), ideally on a fresh macOS
user account, following `docs/RELEASE.md` and "TestFlight plan" in
`docs/APP_STORE.md`.

- [ ] Calendar Full Access grant, deny, revoke and recovery.
- [ ] Notification allow, deny and delivery.
- [ ] Menu-bar visibility, compact transitions and popover anchoring on crowded,
      notched and external displays.
- [ ] Global shortcuts.
- [ ] VoiceOver focus and order; keyboard-only use; Increased Contrast; Reduce
      Motion.
- [ ] Gatekeeper launch of the notarized DMG on a clean account.
- [ ] macOS 13 hardware: launch, alerts and popover.
