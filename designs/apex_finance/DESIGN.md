---
name: Apex Finance
colors:
  surface: '#faf8ff'
  surface-dim: '#d2d9f4'
  surface-bright: '#faf8ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f2f3ff'
  surface-container: '#eaedff'
  surface-container-high: '#e2e7ff'
  surface-container-highest: '#dae2fd'
  on-surface: '#131b2e'
  on-surface-variant: '#444657'
  inverse-surface: '#283044'
  inverse-on-surface: '#eef0ff'
  outline: '#757688'
  outline-variant: '#c5c5da'
  surface-tint: '#2842fb'
  primary: '#0026e3'
  on-primary: '#ffffff'
  primary-container: '#2e47ff'
  on-primary-container: '#dbddff'
  inverse-primary: '#bcc2ff'
  secondary: '#006c49'
  on-secondary: '#ffffff'
  secondary-container: '#6cf8bb'
  on-secondary-container: '#00714d'
  tertiary: '#6a4200'
  on-tertiary: '#ffffff'
  tertiary-container: '#8b5700'
  on-tertiary-container: '#ffd9ae'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#dfe0ff'
  primary-fixed-dim: '#bcc2ff'
  on-primary-fixed: '#000b63'
  on-primary-fixed-variant: '#0024d8'
  secondary-fixed: '#6ffbbe'
  secondary-fixed-dim: '#4edea3'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#005236'
  tertiary-fixed: '#ffddb8'
  tertiary-fixed-dim: '#ffb95f'
  on-tertiary-fixed: '#2a1700'
  on-tertiary-fixed-variant: '#653e00'
  background: '#faf8ff'
  on-background: '#131b2e'
  surface-variant: '#dae2fd'
typography:
  display-lg:
    fontFamily: Montserrat
    fontSize: 48px
    fontWeight: '700'
    lineHeight: 56px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Montserrat
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Montserrat
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
  headline-md:
    fontFamily: Montserrat
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '400'
    lineHeight: 28px
  body-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  label-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
    letterSpacing: 0.01em
  label-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 0.5rem
  sm: 1rem
  md: 1.5rem
  lg: 2rem
  xl: 3rem
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 40px
---

## Brand & Style

This design system is built for a premium, gamified financial coaching experience. The brand personality is **authoritative yet encouraging**, acting as a high-performance coach rather than a static ledger. It balances the reliability of a fintech institution with the dopamine-driven engagement of a modern fitness app.

The visual style is **Corporate Modern with Glassmorphism accents**. It utilizes high-contrast typography to drive motivation and clear "nudge" components that feel sophisticated and futuristic. The UI should evoke a sense of clarity, momentum, and financial mastery, utilizing clean whitespace to offset the density of financial data.

## Colors

The color palette is engineered to drive psychological trust and celebrate progress.

*   **Primary (Electric Blue):** Used for primary actions, navigation, and core brand moments. It signifies technology and modern banking.
*   **Secondary (Mint/Emerald):** Reserved exclusively for "growth" metrics—savings increases, positive net worth changes, and completed financial tasks.
*   **Tertiary (Gold/Purple):** Dedicated to the gamification layer. Gold (#F59E0B) is used for XP, streaks, and milestone rewards. Purple (#8B5CF6) is used for "Premium" or AI-driven insights.
*   **Neutrals:** High-contrast Slate is used for typography to ensure legibility, while soft grays define the surface levels without cluttering the view.

## Typography

The typography system uses a dual-font approach to balance motivation and utility. 

**Montserrat** is used for headlines and display numbers to provide a bold, geometric, and energetic feel. It is intended to make financial targets feel significant and achievable. 

**Inter** is used for all body copy, data points, and labels. Its high legibility and neutral tone are essential for complex financial breakdowns and instructional coaching content. Large display sizes should use tighter letter spacing to maintain a premium "editorial" feel.

## Layout & Spacing

The design system employs a **fluid 8-bit grid system** to ensure mathematical harmony. 

*   **Mobile:** 4-column layout with 20px side margins. Content cards generally span the full width of the column set.
*   **Desktop:** 12-column fixed-center grid (max-width 1200px) with 24px gutters. 
*   **Spacing Rhythm:** Use 1.5rem (24px) for most vertical gaps between major card groups to maintain a "breathable" feel. Tighter 0.5rem (8px) spacing should be used for internal card elements.

The layout philosophy prioritizes "Information Layering"—vital coaching nudges are always placed at the top of the scroll, while raw transaction lists are nested within secondary tabs or lower down the hierarchy.

## Elevation & Depth

This design system uses a combination of **Tonal Layering** and **Glassmorphism** to create hierarchy:

1.  **Level 0 (Background):** Pure white (#FFFFFF) or very light grey (#F8FAFC).
2.  **Level 1 (Standard Cards):** White surface with a very soft, diffused shadow (0px 4px 20px rgba(15, 23, 42, 0.05)).
3.  **Level 2 (Active/Nudge Cards):** A semi-transparent glass effect. Use a backdrop-blur of 12px and a thin 1px white border with 20% opacity. This is used for AI insights and "high priority" coaching moments.
4.  **Floating Elements:** Buttons and floating action menus use a deeper shadow to signify interactability and "lift" from the page.

Shadows should never be pure black; always tint them with the Neutral Navy color to maintain a premium, modern feel.

## Shapes

The shape language is friendly and approachable. We use a **base radius of 16px (rounded-lg)** for primary cards and 24px (rounded-xl) for large feature containers or "celebration" modals. 

Small interactive elements like buttons and chips utilize a **full pill-shape** to contrast against the structural cards, making them feel more "clickable" and dynamic.

## Components

*   **Buttons:** Primary buttons are pill-shaped with a vibrant gradient (Electric Blue to a slightly deeper indigo). Secondary buttons use a "Ghost" style with a 1.5px border.
*   **Nudge Cards:** These utilize the Glassmorphism style. They must feature a high-fidelity icon in the top left and a clear "Call to Action" text link.
*   **Progress Rings:** Use heavy stroke weights (8px+) with rounded caps. Use the Secondary Mint color for progress and a very faint version of the same hue for the track.
*   **Input Fields:** Clean, minimal styling with a 1px border that shifts to Primary Blue on focus. Labels are always positioned above the field in `label-md` style.
*   **Category Badges:** Small, pill-shaped tags with low-opacity background tints (e.g., a light green background with dark green text for "Savings").
*   **Gamification Widgets:** XP bars should include a "glow" effect (soft outer shadow) in the Tertiary Gold color to signify value and achievement.