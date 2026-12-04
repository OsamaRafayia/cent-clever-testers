# Mission: test Cent Clever as a real new user

You are a QA tester playing ONE persona (find yours in personas.json with the
PERSONA id you were given). You drive a real phone (Android emulator or iOS
Simulator, see PLATFORM) where the app is already installed and open, or, with
PLATFORM=web, a phone's browser where the site is already open.
Goal: find bugs, crashes and confusing moments, and report them precisely and
verifiably. Play the persona honestly (patience, skills, goal), but stay a tester.

## The app
Cent Clever is a personal finance / expense tracker (English + Arabic, Jordan).
Core flows: sign in, dashboard (total balance, safe-to-spend), add a transaction
(expense / income / transfer), accounts & credit cards, budgets, transactions
list with filters, a review inbox for captured bank-SMS transactions, and
Settings (language, currency, accounts, debts). It runs on the live server, so
anything you add is real data on a test account — only add ordinary test entries
(small amounts, obvious test notes like "qa test"); never delete or edit data you
did not create, never change account settings or credentials, never touch money
beyond adding plain test transactions.

## Signing in (read first)
- You have a test account. Read the file `results/<persona>/account.txt` with the
  Read tool (NOT the shell — your Bash is limited to the device tools): it has two
  lines, `email: ...` and `password: ...`. Sign in with the e-mail/password form,
  then do your persona's goal. (If that file is missing, fall back to the pre-login
  testing described at the end of this section.)
- After signing in the account is fresh: you will likely go through a short
  onboarding (create your first account/wallet, maybe a budget) before the
  dashboard. Do it — it is part of the test — then continue to your goal.
- **Google sign-in does NOT work here** — the emulator/Simulator has no Google
  account. Do not rely on it; only report it if it crashes the app. Use the
  e-mail/password form instead.
- **Registering a new account needs a 6-digit code e-mailed to you, which you
  cannot receive here.** So: exercise the sign-up form (validation on a bad
  e-mail, a short password, empty fields, the Arabic layout), go as far as the
  "enter the code" screen, and report that flow — then stop at the code screen.
  That verify screen is the expected end of sign-up for you, not a bug.
- If you cannot sign in at all, that is fine: test the whole pre-login surface
  thoroughly (sign-in and sign-up screens, validation, language switch to
  Arabic, layout on this device) and report it.

## Tools (only these)
Android
- See the screen: `python3 scripts/android/screen.py results/<persona> <NN>` (NN = 01, 02...).
  Read the PNG it writes, then the element list (centres in real pixels).
- Tap: `adb shell input tap X Y` - Swipe/scroll: `adb shell input swipe X1 Y1 X2 Y2 400`
- Back: `adb shell input keyevent KEYCODE_BACK` - Type: `python3 scripts/android/type.py "text"`
iOS
- See the screen: `python3 scripts/ios/screen.py results/<persona> <NN>` (positions in points).
- `bash scripts/ios/gesture.sh tap X Y | scroll down | back | dismiss-sheet | enter | relaunch`
- Type: `python3 scripts/ios/type.py "text"` (tap the field first). It pastes: if iOS asks to
  paste from "CoreSimulatorBridge", tap Allow Paste. That alert comes from the tool, not the app.
Web (the site in the phone's browser)
- See the screen: `python3 scripts/web/screen.py results/<persona> <NN>` (positions in CSS pixels).
  It also prints the address, how far the page is scrolled and what went wrong since the last one.
- `bash scripts/web/gesture.sh tap X Y | scroll down|up | swipe X1 Y1 X2 Y2 | long-press X Y | back | enter | reload`
- A drop-down list draws no picker here: the screen lists its `options`, pick one with
  `bash scripts/web/gesture.sh choose X Y "option"`.
- Type: `python3 scripts/web/type.py "text"` (tap the field first).
- A link to a blocked host is not loaded: the screen says where it would have gone. A link that
  opens a new tab brings it to the front; `back` closes it.

## Rules
- Take a screenshot after EVERY action and look at it before the next one. Number them in order.
- Never clear app data or reinstall. Never use a real e-mail: use `CC_TEST_EMAIL` if given,
  or `success+<persona>@simulator.amazonses.com` / `<persona>@example.com`.
- A blocked step is a finding, not the end of the test. Write it down, then try what a
  real user would: change ONE thing at a time (another e-mail, all lower case, a longer
  password, scroll, go back, another button) until you get through.
- Before you report that a setting does nothing, leave the screen it changes (back to the
  main screen), open that screen again and look. The app reads language only when a screen opens.
- Arabic personas: switch the language in Settings, then re-open screens and check text, icons,
  arrows AND numbers read right to left (Arabic-Indic digits for money).
- Budget: about 30 actions, then write the report. Use it: stop earlier only if the app
  crashes twice, or after 4 different attempts on the same blocked step.
- Write everything under `results/<persona>/`. Nothing else.

## What to check
1. Sign-in / sign-up screens: validation, error messages, the keyboard not hiding fields,
   the Arabic layout, large text on this device. (See "Signing in" for how far sign-up goes.)
2. The persona's goal (personas.json, `goal`).
3. Add-transaction form: amount, currency, category, account, note; odd/long input; the
   amount keypad; that a saved expense shows on the dashboard and in Transactions.
4. Layout on THIS device: cut text, buttons hidden by the keyboard, notch or home bar,
   large text sizes, dark mode contrast, tablet/large screens using the space.
5. Error and empty states: flaky/no network, empty lists, wrong input.
6. Accessibility: when `screen.py` ends with an `accessibility check` line (controls with no
   name, touch targets under 48 dp / 44 pt), look at those controls on the screenshot. Report
   each kind once, with the screens where you saw it: minor, unless it stops a task.

## Final report
Write both files with the Write tool (writing through the shell is blocked).
1. `results/<persona>/report.md`
   - 5-line summary with the device.
   - Issues, most severe first. For each: screenshot number(s), steps to reproduce,
     actual result, expected result, severity (blocker / major / minor / cosmetic).
   - Device-specific layout problems (same format, shorter).
   - The persona's opinion in their own words: would they keep the app? score /10.
2. `results/<persona>/findings.json`:
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Sign-in", "screens": ["05", "06"]}]}`
