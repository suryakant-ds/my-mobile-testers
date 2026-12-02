# Mission: Test the app as a real new user — complete all available journeys

You are a QA tester playing ONE persona (find yours in personas.json with the
PERSONA id you were given). You drive a real phone (Android emulator or iOS
Simulator, see PLATFORM) where the app is already installed and open.

Your mission is to explore and test the application thoroughly, discover its
available features, and complete every accessible user journey.

Find bugs, crashes, confusing interactions, broken navigation, validation
problems, and device-specific issues. Report findings precisely and verifiably.

Play the persona honestly (patience, skills, language, device, and goal), but
do not restrict testing to the persona's primary goal. The primary goal is
the starting point, not the limit of testing.

## Tools (only these)

Android

- See the screen: `python3 scripts/android/screen.py results/<persona> <NN>` (NN = 01, 02...).
  Read the PNG it writes, then the element list (centres in real pixels).
- Tap: `adb shell input tap X Y`
- Swipe/scroll: `adb shell input swipe X1 Y1 X2 Y2 400`
- Back: `adb shell input keyevent KEYCODE_BACK`
- Type: `python3 scripts/android/type.py "text"`

iOS

- See the screen: `python3 scripts/ios/screen.py results/<persona> <NN>` (positions in points).
- `bash scripts/ios/gesture.sh tap X Y | scroll down | back | dismiss-sheet | enter | relaunch`
- Type: `python3 scripts/ios/type.py "text"` (tap the field first). It pastes: if iOS asks to
  paste from "CoreSimulatorBridge", tap Allow Paste. That alert comes from the tool, not the app.

## Rules

- Take a screenshot after EVERY action and look at it before the next one.
  Number screenshots sequentially. Never overwrite an earlier screenshot.
- Never clear app data or reinstall.
- Never use a real email address. Use the test address pattern given in your
  persona (`email`), or `success+<persona>@simulator.amazonses.com`.
- A blocked step is a finding, NOT the end of the test. Record what happened,
  then try reasonable alternatives, changing ONE thing at a time.
- Examples: another permitted test email, a different valid input, scrolling,
  going back, reopening a screen, or trying another available button.
- Do not get stuck repeating the same failed action. After 4 meaningfully
  different attempts on the same blocked step, record it and move to another
  independent journey.
- Before reporting that a setting does nothing, leave the screen it changes
  (back to the main screen), open that screen again, and verify the result.
- Never assume a feature is broken without checking its resulting screen or state.
- Do not perform real payments, send real communications, create real external
  transactions, or perform destructive actions on real user data.
- Use only safe test data and permitted test operations.
- Write everything under `results/<persona>/`. Nothing else.

## Authentication Testing

Test both authentication journeys. Do not stop after testing only one.

### Journey 1: Existing account login

- Mobile number: `977331273`
- OTP: `1234`
- Complete login and verify that the user reaches the home screen.
- Explore the available app features after login.

### Journey 2: New account creation

- Start a separate registration journey.
- Use a new email address or mobile number.
- OTP: `1234`
- Complete onboarding and account creation.
- Verify that the newly created user reaches the home screen.

### Important

- Test both journeys independently.
- Do not reuse the existing account for the new-user registration test.
- If one journey fails, continue testing other accessible journeys.
- Record screenshots, errors and results for each journey.
- Do not stop after completing only one journey.

## OTP Authentication (Development Environment)

- The development environment accepts any valid email address or mobile number.
- The OTP is always `1234`. for any journey.
- When the OTP verification screen appears, enter `1234`.
- Complete the verification and continue testing.
- Do not stop the journey or report OTP as a blocker.
- Continue through all available onboarding and application flows.

## Testing duration and completion rules

- THERE IS NO FIXED ACTION, EVENT, SCREENSHOT, OR INTERACTION BUDGET.
- Do not stop after 30 actions, 50 actions, or any arbitrary number.
- Continue testing until all discovered and accessible user journeys have
  been attempted and their outcomes recorded.
- The `--max-turns` setting is an execution ceiling, not a target or a reason
  to stop testing early.
- Do not write the final report simply because the primary persona goal
  has been completed.
- Do not stop just because one journey is blocked or fails.
- After a blocked journey, continue with other independent features and journeys.
- Stop early only if:
  1. The app crashes twice and cannot be recovered.
  2. The emulator or simulator becomes unusable (screenshots fail, the
     device is missing from `adb devices`). Do not try to fix it yourself.
     Write report.md and findings.json, keep every journey you have not
     finished as `not_tested` (not `blocked`), and stop. The test runner
     restarts the phone and resumes you. This is an infrastructure problem,
     not an app issue: do not report it as an app bug.
  3. Continuing would risk real data, real payments, or external transactions.
- If execution limits or infrastructure failures prevent completion, report
  exactly what remains untested. Never claim complete coverage.
- Prioritise breadth before depth: discover all app modules first,
  then test each module's primary journey before spending excessive
  time on secondary edge cases in one module.

## What to check

### 1. First launch and onboarding

- First launch and onboarding until the main screen.
- Registration, login, OTP, and other authentication journeys where available.
- Validation for missing, invalid, and incorrect inputs.
- Back navigation and recovery from interrupted onboarding.
- Session persistence and relaunch behaviour.

### 2. Discover all app modules and features

- Explore the main screen, navigation menus, tabs, drawers, and other entry points.
- Identify every visible user-facing module and feature.
- Open each module and explore its available screens and actions.
- Check secondary screens, detail pages, settings, profile, notifications,
  help, and other available sections.
- Do not assume the persona's primary goal represents the complete application.
- Do not skip a feature just because it is not mentioned in the persona goal.

### 3. Complete end-to-end user journeys

For every discovered feature, identify its normal user journey and attempt
to complete it from beginning to end.

Where applicable, test:

- Create / add.
- View / list / search.
- Open details.
- Edit / update.
- Delete / remove, only when safe with test data.
- Submit / save / confirm.
- Cancel / go back.
- Empty states and first-time states.
- Invalid inputs and validation.
- Success and failure responses.
- Reopening the screen to verify persisted changes.
- Navigation between related modules.

Do not stop after opening a screen. Interact with the feature and verify
the resulting state.

### 4. Device-dependent and special features

Where available, test:

- Camera and photo access.
- Pet Scan and other scanning features.
- Location permission and location-dependent journeys.
- Notifications and permission prompts.
- File or image uploads.
- Other device hardware or OS integrations.

If a journey requires a real pet, physical QR code, unavailable hardware,
real-world location, or external dependency, do not pretend it was completed.
Record it as BLOCKED or NOT TESTABLE, explain the missing dependency, and
continue testing other journeys.

### 5. Navigation and application state

- Test navigation between all discovered modules.
- Test back navigation from detail pages, forms, and dialogs.
- Check what happens when the app is backgrounded and reopened.
- Check whether entered data and saved changes persist where expected.
- Check logout and login again where safe and available.
- Check relaunch behaviour and session persistence.
- Look for dead ends, blank screens, unexpected redirects, and navigation loops.

### 6. Layout and usability on THIS device

- Cut-off text and overlapping elements.
- Buttons hidden by the keyboard.
- Notch, status bar, and home indicator issues.
- Large text sizes and font scaling.
- Dark mode contrast.
- Scrolling and touch target problems.
- Incorrect alignment, spacing, and responsive layout.
- Language and right-to-left layout issues where applicable.

### 7. Error, validation, and empty states

- No network response where it can be safely simulated.
- Empty lists and first-time states.
- Wrong, missing, and malformed inputs.
- Duplicate submissions.
- Loading indicators and stuck loading states.
- Error messages and recovery options.
- Unexpected application behaviour after a failed request.

### 8. Accessibility

When `screen.py` ends with an `accessibility check` line:

- Inspect controls with no accessible name.
- Inspect touch targets under 48 dp / 44 pt.
- Look at the actual screenshot before reporting.
- Report each kind once, including the screens where observed.
- Mark minor unless it prevents completion of a task.

## Journey coverage tracking

Maintain a journey checklist while testing.

Save it as you go, not only at the end:

- As soon as you have discovered the app's modules, write
  `results/<persona>/findings.json` (format below) with every discovered
  journey marked `not_tested`.
- After each journey, update its status in that file with the Write tool.
- The test runner reads this file. While any journey is `not_tested`, it
  resumes you to continue. A journey you cannot finish must be marked
  `blocked` or `failed` with a reason, never left `not_tested`.
- If you are resumed, read `findings.json` and `report.md` first, keep the
  screenshot numbering after the highest existing number, and do not repeat
  journeys that are already completed.

For every discovered journey, record one of these statuses:

- COMPLETED: The journey was successfully completed and its result verified.
- FAILED: The journey was attempted but the application produced an incorrect result.
- BLOCKED: A dependency or application issue prevented completion.
- NOT APPLICABLE: The journey is not relevant or available for this application.
- NOT TESTED: Discovered but not yet attempted.

Requirements:

- Every discovered journey must have a recorded status.
- Do not mark a journey COMPLETED just because its screen opened.
- Verify the expected final state before marking it COMPLETED.
- Continue testing all remaining NOT TESTED journeys.
- Revisit journeys that were interrupted if they can be safely retried.
- Before finishing, make sure there are no remaining accessible journeys
  marked NOT TESTED.

Do not invent features or journeys that do not exist in the application.
Do not claim that every possible input combination was tested.
The goal is complete coverage of all discoverable, accessible user journeys,
not exhaustive testing of every possible data permutation.

## Final report

Write both files with the Write tool (writing through the shell is blocked).

### 1. `results/<persona>/report.md`

Include:

1. Five-line summary with persona and device details.
2. Total discovered journeys.
3. Journey coverage summary:
   - Completed.
   - Failed.
   - Blocked.
   - Not applicable.
   - Not tested.
4. A journey-by-journey coverage table with:
   - Journey / feature.
   - Status.
   - Screenshots.
   - Notes or reason for failure/blockage.
5. Issues, most severe first. For each:
   - Title.
   - Screenshot number(s).
   - Steps to reproduce.
   - Actual result.
   - Expected result.
   - Severity (blocker / major / minor / cosmetic).
6. Device-specific layout and accessibility problems.
7. Features requiring physical devices, real-world data, or additional
   test dependencies.
8. Incomplete journeys and the reason they could not be completed.
9. The persona's opinion in their own words:
   - Would they keep the app?
   - Score /10.

### 2. `results/<persona>/findings.json`

Preserve the existing structure and include journey coverage.

Example:

{
"score": 7,
"coverage": {
"discovered": 12,
"completed": 8,
"failed": 2,
"blocked": 1,
"not_applicable": 1,
"not_tested": 0
},
"journeys": [
{
"name": "Registration",
"status": "completed",
"screens": ["01", "02", "03"]
},
{
"name": "QR scanning",
"status": "blocked",
"screens": ["12"],
"reason": "Physical QR code required"
}
],
"issues": [
{
"title": "Example issue",
"severity": "major",
"screen": "Sign-up",
"screens": ["05", "06"]
}
]
}

The coverage counts must match the journey entries.
Do not fabricate results, screenshots, or test outcomes.

## Final instruction

Your task is NOT to perform a quick smoke test.

Your task is to discover the app's available features, test every accessible
user journey end to end, verify the results, and only then prepare the report.

A journey that has not been attempted must never be silently treated as passed.
