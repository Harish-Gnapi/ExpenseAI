---
name: ExpenseAI
description: Black surfaces, geometric typography, and a floating violet action dock.
colors:
  primary: "#B18AFF"
  background: "#000000"
  surface: "#101010"
  card: "#151515"
  text: "#FAF9FC"
  secondary-text: "#B0B0B0"
  income: "#35C58A"
  expense: "#FF6B78"
typography:
  display:
    fontFamily: Outfit
    fontSize: 42px
    fontWeight: 300
    lineHeight: 1.03
    letterSpacing: -1.4px
rounded:
  transaction: 22px
  summary: 30px
  dock: 48px
spacing:
  transaction-padding: 12px
  screen-inset: 24px
---

# Design System: ExpenseAI

## Overview

The user selected the Fintora Behance reference on September 8, 2026, replacing the previous cobalt direction.

The primary screens use black space, lightweight split headings, compact rounded records, and a floating dock. Dimensions below are Flutter logical pixels.

## Colors

- Black canvas #000000, neutral surfaces #101010 and #151515.
- Violet accent #B18AFF, white primary text, neutral secondary text, green income and red expenses.
## Typography

Bundled Outfit variable font, licensed under OFL. The reference's Lufga font was not provided; Outfit is the geometric substitute. Shared headings use the display role above. Transaction titles use 14px medium text with single-line ellipsis; amounts scale down in their right-aligned column.

## Layout

Every primary tab shares a header with the ExpenseAI logo and title, a Shared expenses action, and a Settings/profile action. The tab viewport is clipped above the dock; the shell reserves the dock's full height instead of letting content scroll beneath it. Activity transactions scroll vertically with monthly groups. Filter pills scroll horizontally. The dock is centered with 28px horizontal outer padding and bottom safe-area clearance.

## Elevation & Depth

Records use flat tonal separation. The dock uses a translucent glass gradient, a light rim, and 24px backdrop blur within its reserved area. Dark mode uses charcoal and violet tints with a translucent selection lens; light mode uses white shell tints and an opaque charcoal selection lens (#55555D) to keep the white active glyph legible. Inactive glyphs are #969696 in dark mode and #62626B in light mode. The central action uses a pale edge and restrained shadow; the home summary has a violet gradient.

## Shapes

Rounded transaction containers, pill search and filters, circular icons, and circular dock controls define the system. Transaction corners are 22px and the home summary corners are 30px.

## Components

- Search and working Status, Date, Source, and Type pill filters with monthly transaction groups. Source reflects the app's stored capture method.
- Month headers explicitly display **Net**: income minus expenses in the currently filtered group. This is neither gross transaction volume nor a bank balance.
- Transactions show signed amounts, with green income and red expenses. Tap opens editing; swipe deletion requires confirmation.
- Home contains only the BudgetStatusCard and conditional attention banners for sync/errors, transactions needing review, and notification permission. It has no transaction rows, group or goal previews, or shortcut grids. Monthly spending excludes income. The card shows the current month, spending, remaining or over-budget amount, and budget progress; absent budgets have an explicit unavailable state.
- Floating five-button glass dock, max width 330px and height 72px, with a persistent circular base beneath every icon and a moving circular selection lens. The vector icons map a filled home to Home, a transaction list to Activity, people to Groups, and a target to Goals; selected icons are white and inactive icons gray. The single central violet Add control retains its white plus icon. Controls retain accessible tooltips and semantics.
- Dock selection moves over 360ms; press scales over 160ms; app pages fade and move over 340ms. Reduced motion is supported. Behance exposes static panels, so timings are an interpretation.
- Home, Activity, Groups, and Goals are the four tab destinations. The central Add action opens expense entry in a modal bottom sheet. Budget management remains in Settings, and Insights is available from Activity.
- Quick entry leads with the focused amount field; a positive amount is the only required input. Merchant is optional. One category chip starts at Uncategorized and opens the full picker. Conservative local merchant suggestions remain editable, and a manual category choice takes precedence over later suggestions. Uncategorized is distinct from the deliberate Other category.
- Date and time, notes, and receipt scanning sit behind More details; collapsing it preserves entered values. The save action remains at the bottom of the sheet above the keyboard. Validation and save failures preserve the entry. Sheet and detail transitions respect reduced motion.
- Activity uses a compact heading and wrapping month summaries to prioritize visible records. Type distinguishes Expense and Income; Source independently identifies Manual, notification capture (Automatic), and Receipt. Broader transaction kinds and category taxonomy remain deferred.
- Real expense data remains authoritative. Synthetic records exist only in the separate integration test application.

## Do's and Don'ts

- Do preserve signed financial meaning and distinguish spending from income.
- Do retain real destinations, accessible control names, safe-area clearance, and reduced-motion support.
- Don't describe the substituted font or interpreted motion timing as exact original assets.
- Don't place synthetic demonstration records in the production data store.

### Home proportions
The budget status card scales to 57% of display height, bounded at 380–500 logical pixels and allowed to grow for text. Spending, remaining/monthly limit, and progress form three groups. Keep the violet gradient and status-only content. Animate progress for 650ms with easeOutCubic; disable it with the system reduced-motion setting. Do not fill the remaining space with duplicate Activity or Groups content.
