# FamilyCare - UI Guide

> Read this file before building or changing any screen or widget.
> Values marked **(to confirm)** are proposed defaults. There is no existing design, so these defaults are the starting point. If you choose a different brand color, font, or size, update this file first, then build. Never hardcode design values in widgets: always use the theme and the tokens below.

## 1. Design principles

1. **Calm and trustworthy.** This app handles health and family stress. Use soft colors, clear text, no flashy effects.
2. **Clarity before beauty.** One main action per screen. Plain words. No medical jargon unless it comes from the prescription.
3. **Never rely on color alone.** Every status has an icon and a text label as well as a color.
4. **Safe by design.** Risky actions (confirming a dose) are deliberate and hard to trigger by accident.
5. **Works for everyone in the family.** Large touch targets, readable text, Arabic/RTL from day one, and a very simple view for the care recipient.
6. **Consistent.** The same thing looks and behaves the same way everywhere. Reuse shared widgets from `lib/core/widgets`.

## 2. Design tokens (to confirm)

Implement tokens in `lib/core/theme/` as a Material 3 `ThemeData` plus a `ThemeExtension` for custom values (status colors, spacing). Widgets read them through `Theme.of(context)`, never raw hex values.

### 2.1 Colors

| Token | Light | Use |
|---|---|---|
| `primary` | `#1F7A8C` | Main buttons, active navigation, links |
| `onPrimary` | `#FFFFFF` | Text and icons on primary |
| `primaryContainer` | `#D6EEF2` | Selected chips, highlighted cards |
| `secondary` | `#4A6572` | Secondary actions |
| `background` | `#F7FAFB` | Screen background |
| `surface` | `#FFFFFF` | Cards, sheets, dialogs |
| `onSurface` | `#1B2B30` | Main text |
| `onSurfaceVariant` | `#55666C` | Secondary text |
| `outline` | `#C9D6DA` | Borders, dividers |
| `error` | `#B3261E` | Errors, destructive actions |

**Status colors** (always paired with an icon and a label):

| Status | Color | Icon | Label |
|---|---|---|---|
| Taken / done / completed | Green `#2E7D32` | check circle | "Taken", "Done" |
| Pending / scheduled / open | Blue `#1F7A8C` | schedule / circle | "Pending", "Scheduled" |
| Needs attention / due soon | Amber `#B26A00` | warning amber | "Needs attention" |
| Unconfirmed (missed) | Orange-red `#C2410C` | help / error outline | "Not confirmed" |
| Cancelled / ended / paused | Gray `#6B7A80` | cancel / pause | "Cancelled", "Paused" |

- Dark theme: provide it with the same token names, but build the light theme first. Dark values must be defined before shipping dark mode (not v1 if the spec postpones it).
- Check contrast: text must reach at least **4.5:1**, large text and icons **3:1**. Verify every token pair.
- Wording for "unconfirmed": never say "missed" in a blaming way. A missing confirmation does not prove the dose was not taken, and it must never be shown as "taken".

### 2.2 Typography

- Font: one family with Latin and Arabic support, such as Noto Sans + Noto Sans Arabic or IBM Plex Sans + IBM Plex Sans Arabic **(to confirm)**. Bundle the font files as assets so they work offline. Do not add a font package without approval.
- Use Material 3 text roles only: `displaySmall`, `headlineMedium`, `titleLarge`, `titleMedium`, `bodyLarge`, `bodyMedium`, `labelLarge`.

| Role | Size / weight | Use |
|---|---|---|
| `headlineMedium` | 28 / semibold | Page greeting, Dad's view titles |
| `titleLarge` | 22 / semibold | Screen titles, card headings |
| `titleMedium` | 16 / semibold | Section headings, list item titles |
| `bodyLarge` | 16 / regular | Main text |
| `bodyMedium` | 14 / regular | Secondary text, captions |
| `labelLarge` | 14 / medium | Buttons, tabs, chips |

- Minimum body text: 14 sp (family view), 20 sp (Dad's view).
- Text must scale with system font size. Test at 200%. Never fix a text height that clips scaled text.
- Do not use all caps. Do not use text smaller than 12 sp.

### 2.3 Spacing, shape, elevation

- Spacing scale (use only these): `4, 8, 12, 16, 24, 32, 48`. Screen horizontal padding: `16` on mobile, `24` on wide screens.
- Radius: cards `16`, buttons `12`, chips and inputs `12`, bottom sheets `24` (top corners), avatars `circular`.
- Elevation: cards use a thin outline or elevation 0-1. Avoid heavy shadows.
- Icon size: `24` standard, `32` in Dad's view.

## 3. Layout and navigation

### 3.1 Breakpoints

| Width | Layout |
|---|---|
| Under 900 dp | **Mobile:** bottom navigation bar, single column |
| 900 dp and over | **Desktop/tablet:** left sidebar, content area with max width 1100 dp, centered |

Use one `AppShell` widget in `lib/core` that switches between them. Pages never build their own navigation.

### 3.2 Navigation items

- **Mobile bottom bar (5 items):** Home, Medications, Family, Appointments, Profile.
- **Desktop sidebar:** the same five plus **Health records**.
- **Top bar:** screen title, notifications bell (with unread dot), and "Preview Dad's view" action. On wide screens the bell and Dad's view stay in the top bar.
- Each destination keeps its own scroll position and back stack (go_router shell routes).
- Detail screens (medication details, appointment details) open as pushed pages on mobile and as a side panel or dialog on wide screens.

## 4. Component rules

Build these once in `lib/core/widgets/` and reuse them. Do not create one-off versions.

| Component | Rules |
|---|---|
| **Primary button** | Filled, full width on mobile forms, min height 48. One per screen. |
| **Secondary button** | Outlined or tonal. |
| **Text button** | Low-priority actions (Skip, Cancel). |
| **Destructive button** | Uses `error` color. Always asks for confirmation. |
| **Card** | `surface`, radius 16, padding 16, 12 gap between cards. Whole card tappable only if it opens details, with ripple and semantics. |
| **Status chip** | Icon + text + status color (section 2.1). Never color only. |
| **Dose row** | Medication name, dosage, time, status chip, assigned caregiver avatars, and a "Confirm" action if pending. |
| **Task row** | Checkbox (48x48 tap area), title, assignee avatar, due text. Done tasks show strike-through plus a "Done" label. |
| **Appointment card** | Title, doctor, date and time, location, accompanying caregiver. |
| **Avatar** | Initials on a colored circle. 32 (lists), 40 (cards), 64 (profile). |
| **Section header** | `titleMedium` plus an optional "See all" text button. |
| **Tabs** | Used for Today / History and Upcoming / Past visits. Selected tab clear in both color and weight. |
| **Form fields** | Visible label above the field (not only a placeholder), helper text, inline error text under the field. |
| **Dialog** | Title, one sentence, two buttons. Primary action on the right (left in RTL). |
| **Bottom sheet** | Used on mobile for quick forms like Add task. Drag handle visible. |
| **Snackbar** | Short confirmation after an action ("Task added"). Include Undo where possible. |

### Forms
- Validate on submit and on field exit, not on every keystroke.
- Keep forms short. Long forms (Add medication) are split into clear sections: Prescription details, Schedule times, Caregivers, Photo (optional).
- "Add another time" for medication schedules uses a visible text button with a plus icon.
- Disable the submit button only while saving, and show a progress indicator inside it. Prevent double submit.
- Dates and times use the system pickers. Show the care recipient's time zone where times matter.
- Unsaved changes: ask before leaving a form with data.

## 5. Every screen needs four states

Each data screen implements all of these with shared widgets:

| State | What to show |
|---|---|
| **Loading** | Skeleton placeholders that match the content shape. Never a blank screen. |
| **Empty** | Friendly illustration or icon, one sentence, and a clear action ("No medications yet. Add the first one."). |
| **Error** | Plain message, what the user can do, and a **Retry** button. No technical text. |
| **Success** | The content. |

Also handle **offline**: show a small banner "You are offline. Changes will not be saved." Never pretend a dose was confirmed if the request failed.

## 6. Screen guidance

| Screen | Key UI rules |
|---|---|
| **Sign in** | Email, password, one primary button, link to sign up. Show/hide password. Friendly error text. Our own forms built on `AuthRepository` (Firebase Auth). The screen never imports a Firebase package. Include a "Forgot password" action. |
| **Sign up** | Name, email, password, link back. Then the setup flow (steps 1 of 2, 2 of 2 indicator). |
| **Care-recipient setup** | Name field and relationship as selectable chips (Dad, Mom, Parent, Partner, Other loved one). "Other" opens a text field. |
| **Invite family** | Email field + "Add" button, list of added emails with remove buttons, "Skip for now" text button. Make clear invitations are sent after the space is created. |
| **Home** | Order: greeting + care-recipient card, summary cards (doses confirmed, tasks done), next appointment, "needs attention" medication (only if present), today's medications, family responsibilities, recent activity, quick actions. The most urgent item is always highest. |
| **Medications** | Tabs Today / History. Group doses by time of day. Pending doses first. Floating or top "Add medication" action. |
| **Family** | Member cards, tasks list with checkboxes, "Add task" and "Invite family" actions. |
| **Appointments** | Tabs Upcoming / Past visits. Completed visit shows "Add document" in the details. |
| **Appointment details** | Info block, accompanying caregiver, "Mark appointment done", related documents list with view/download/remove (remove asks for confirmation). |
| **Profile** | User card, care-recipient card, settings groups (notifications, privacy, language, account). |
| **Health records** | Category list (Prescriptions, Doctor's notes, Medical history, Other) with counts, then a list of records. Show a lock icon and a short privacy note. |
| **Notifications** | Filter chips (All, Medication, Appointments, Tasks). Unread items marked with a dot and bold title. No sensitive medical detail in the text. |
| **Care profile** | Name, relationship, shortcuts to Dad's view and Health records. |

## 7. Dad's view (care-recipient mode)

The most important screen to keep simple.

- No bottom navigation, no sidebar, no settings. One screen, one task: take medication.
- Text: body 20 sp or more, titles 28 sp or more. Icons 32 or more.
- Medication card: large photo, name, dosage, time. One big button "I took this", height 64 or more, full width.
- Tapping it opens a dialog: "Did you take [name] at [time]?" with two large buttons, **"Yes, I took it"** and **"Not yet"**. Only "Yes" confirms.
- After confirming: clear success state (green check and "Done, thank you") and the card moves to a "Taken" section. No celebration animation.
- The next dose is shown at the top with its time in plain language ("Next: 8:00 PM").
- Upcoming appointments appear below, read-only.
- A small "Back to family view" button for caregivers previewing the screen.
- High contrast. No gestures required (no swipe-only actions). No timeouts on dialogs.

## 8. Medication-specific UI rules (safety)

- Show dosage and instructions **exactly as entered**. Never rewrite, abbreviate, or suggest them.
- Show a short note on the add and edit screens: "Enter details exactly as written on the prescription."
- Never show advice such as "take a double dose" or "skip this dose".
- A dose has three visible states: Taken, Pending, Not confirmed. Not confirmed is never displayed as Taken.
- Confirming a dose always shows who confirmed it and when ("Confirmed by Sara, 8:05 AM").
- Prevent double taps and show a progress state while saving.
- Notification and lock-screen text must stay generic ("Medication reminder"), not list the drug name, unless the user enabled detailed previews.

## 9. RTL, language, and text

- Support Arabic and RTL from the first screen. Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `start`/`end`, never `left`/`right`.
- Icons that show direction (back arrows, chevrons) must mirror. Icons that don't (play, check, clock) must not.
- All strings go in the localization files (ARB). No hardcoded text. Support plurals and parameters.
- Format dates, times, and numbers with `intl` for the current locale.
- Layouts must survive text that is 40% longer than English.
- **Tone:** warm, short, respectful. Use "you". No blame, no panic. Example: "No tasks yet. Add one to share the work." Avoid medical or legal claims.

## 10. Accessibility checklist

- Touch targets at least 48x48 dp (64 in Dad's view), with at least 8 dp between targets.
- Every icon button has a `tooltip` or `Semantics` label. Images have meaningful `semanticLabel` or are marked decorative.
- Status is readable by screen readers ("Medication, Paracetamol, 8 AM, status taken").
- Logical focus order, visible focus on wide screens and keyboards.
- Works with TalkBack and VoiceOver, text scale 200%, and reduced motion.
- Forms announce errors to screen readers.
- Respect "reduce animations" and use `MediaQuery.disableAnimations`.

## 11. Motion

- Short and functional: 150 to 250 ms. Standard Material transitions between pages.
- Use motion only for feedback (button press, task check, list item removal), not decoration.
- No auto-playing animations, no confetti, no motion that blocks the user.

## 12. Images and icons

- Icons: Material Symbols (rounded) through the built-in `Icons` set. Do not add an icon package without approval.
- Medication photos: crop to a square, compress before upload, show a placeholder icon if missing, cache network images.
- Avatars: initials fallback when there is no photo.
- Illustrations (empty states): simple, flat, in the primary color family. Keep them small.

## 13. Do and don't (for the AI)

**Do**
- Use `Theme.of(context)` colors and text styles, spacing tokens, and shared widgets.
- Build mobile first, then add the wide layout.
- Add loading, empty, error, and success states to every data screen.
- Use `const` widgets and keep widgets under about 100 lines.
- Add a widget test for every shared component and key state.

**Don't**
- Don't hardcode colors, font sizes, paddings, radii, or strings.
- Don't use color alone to show status.
- Don't invent new components when a shared one exists.
- Don't use `left`/`right` for layout.
- Don't add animation packages, UI kits, or fonts without approval.
- Don't change the navigation structure or the design tokens without approval.
- Don't show real health data in screenshots or tests.

## 14. Review checklist (before marking a screen done)

- [ ] Uses theme tokens only, no hardcoded values
- [ ] Loading, empty, error, and success states exist
- [ ] Works at 360 dp width and at 1200 dp width
- [ ] Works in Arabic/RTL
- [ ] Works at 200% text scale without clipping
- [ ] All tap targets are large enough, all icons are labeled
- [ ] Status is shown with icon + text + color
- [ ] Strings are localized
- [ ] Widget tests pass, `flutter analyze` is clean
