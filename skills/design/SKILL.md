---
name: design
description: Visual design, usability and responsive layout rules. Use when designing, building, changing or reviewing any UI.
user-invocable: false
---

# Design

Follow the look the user asks for, even if that means mirroring another product. If they haven't asked for one, match what the project already has.

Whatever the look, keep a clear visual hierarchy and get the spacing, alignment and transitions right.

## Responsive layout

Check every screen you change at all three sizes in Chromium. Then check it at desktop size in Firefox, and at mobile and desktop size in WebKit, the engine Safari uses.

- **Mobile (390px):** no horizontal overflow, touch targets of at least 44px, and nothing that depends on hover.
- **Desktop (1440px):** a layout that uses the extra width, not a stretched mobile one.
- **Ultrawide (3440px):** content in a centered container with a max width, and body text no wider than about 75 characters.

## Usability

Follow Nielsen's 10 usability heuristics and the Laws of UX. These matter most:

- **Jakob's law:** use familiar patterns and put things where people expect them.
- **Hick's law:** keep choices few, set good defaults, and use progressive disclosure for the rest.
- **Fitts's law:** make common targets large and keep them close to where they're needed.
- **Law of proximity:** group related things with spacing before you reach for borders or cards.
- **Doherty threshold:** respond within 400ms, or show a loading state.
- **Visual hierarchy:** give each screen one primary action, and keep every other button quieter than the content around it.
- **User control:** offer undo or a way out, and save confirmation dialogs for destructive actions.
- **Error recovery:** say what went wrong and what to do next, and keep the user's input.
- **Accessibility:** meet WCAG AA contrast, give everything basic keyboard support with visible focus states, and respect reduced motion.

## Interactions

When something opens, closes, moves or disappears, check each of these:

- **Focus:** it lands somewhere sensible and never gets lost.
- **Escape:** it only closes what's on top, and never loses what was typed somewhere else.
- **Double clicks and double taps:** at a normal speed, the second one can't hit something that just appeared or moved under it.
- **Held keys:** holding Enter or Space only repeats where it's meant to, like zooming, and never presses what focus moves to.
- **Short screens:** everything can still be reached at 390 by 400px, and after the phone is rotated.
- **Scrolling:** the page stays where the user left it.

## AI design clichés

The look you're following comes first, so this only covers what isn't part of it.

Every color, border, background, shadow and icon needs a job. If the screen works just as well without it, take it out.

Leave these out too:

- glassmorphism, gradients and glows
- pills and tinted chips, even for tags, badges and buttons
- purple or indigo as the default accent color
- nested cards, and cards with a colored accent border on one side
- oversized border radii and heavy drop shadows
- emoji, sparkle icons and icons beside headings
- eyebrows, the small labels above headings
- status dots and dot separators
- scroll animations and hover lift
