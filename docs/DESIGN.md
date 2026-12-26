# Design

The visual system. Widgets use the token names below and never raw colour or size values.

## 1. Principles

1. **Answer first.** The dashboard's first screenful shows the next trip, its dates and its status.
2. **Calm and plain.** People check this when they are anxious about a trip. No decoration that competes with the facts.
3. **Never guess on screen.** Unknown price, date or status is labelled as unknown.
4. **Readable for everyone.** Many travellers are older, or read English as a second language. Use short words and allow large text.

## 2. Brand inputs still needed

| Item | Known so far | Action |
|---|---|---|
| Primary and accent colours | Orange `#F7931E` and blue `#0070A1`, matching the live site. The flight form there uses a stronger orange, `#FF6900` | `[CONFIRM]` against the brand file |
| Logo and app icon | Round "TH" badge in orange and blue, seen in screenshots | `[CONFIRM]` Ask for SVG or large PNG |
| Fonts | The website uses Jost for headings and Plus Jakarta Sans for body text | Use the same |
| Display name | The website title says "Travels Hook", the project says "Travelshook" | `[CONFIRM]` one spelling for the store |

Changing any of these later is one edit in the theme file.

## 3. Colour tokens

Light and dark page backgrounds match the website. The other neutrals and the status colours are proposals. Contrast is measured against the page background. Normal text needs at least 4.5.

| Token | Light | Contrast | Dark | Contrast |
|---|---|---|---|---|
| `bg.page` | `#FFFFFF` | | `#01080C` | |
| `bg.surface` | `#F8FAFC` | | `#0F1A20` | |
| `text.primary` | `#0F172A` | 17.9 | `#FFFFFF` | 20.2 |
| `text.muted` | `#475569` | 7.6 | `#94A3B8` | 7.9 |
| `border` (inputs) | `#64748B` | 4.8 | `#64748B` | 4.2 (3.0 is enough for borders) |
| `status.success` | `#166534` | 7.1 | `#86EFAC` | 14.4 |
| `status.warning` | `#92400E` | 7.1 | `#FCD34D` | 14.0 |
| `status.error` | `#B91C1C` | 6.5 | `#FCA5A5` | 10.6 |
| `status.info` | `#1D4ED8` | 6.7 | `#93C5FD` | 11.2 |
| `brand.primary` (button fill) | `#F7931E` | | `#F7931E` | |
| `brand.onPrimary` (text on it) | `#0F172A` | 7.8 on the orange | `#0F172A` | 7.8 on the orange |
| `brand.secondary` (links) | `#0070A1` | 5.5 | `#2FA8DF` | 7.5 |

**Do not copy the website's white text on orange.** Its contrast is only 2.3, which is hard to read. Use the dark text above. For the same reason, orange is a fill colour and never text on a white page.

### How tokens map to `shadcn_ui`

Define these once in a single theme file, as a light and a dark `ShadThemeData`. Widgets read them from `ShadTheme.of(context)` and never contain a hex value.

| Token | `ShadColorScheme` field |
|---|---|
| `bg.page` | `background` |
| `bg.surface` | `card` |
| `text.primary` | `foreground`, `cardForeground` |
| `text.muted` | `mutedForeground` |
| `border` | `border`, `input` |
| `brand.primary` | `primary`, `ring` |
| `brand.onPrimary` | `primaryForeground` |
| `status.error` | `destructive` |
| `status.success`, `status.warning`, `status.info`, `brand.secondary` | No matching field. Put them in the scheme's `custom` colours |

**Icons** come from `LucideIcons` only. No emoji and no mixed icon sets.

## 4. Typography

| Token | Size / line height | Weight | Use |
|---|---|---|---|
| `display` | 32 / 38 | 600 | Hero slide titles on Home only |
| `title.large` | 24 / 32 | 600 | Screen title, section headings on Home |
| `title.medium` | 18 / 26 | 600 | Card title, section heading |
| `body` | 16 / 24 | 400 | Default |
| `body.small` | 14 / 20 | 400 | Supporting details |
| `label` | 14 / 20 | 600 | Buttons, status |

Titles use Jost and everything else uses Plus Jakarta Sans. Both are bundled in `assets/fonts` with their licences. The mapping to `ShadTextTheme` is in `lib/core/theme/app_theme.dart`.

Nothing is smaller than 14. Layouts must still work with the phone's text size at 200%.

## 5. Spacing and shape

- Spacing steps: 4, 8, 12, 16, 24, 32. Screen edge: 16.
- Corner radius: 12 for cards, 8 for inputs and buttons.
- Touch targets: at least 48 by 48.
- Cards use `bg.surface`, without heavy shadows.

## 6. Components

### Booking card

| Order | Content | If missing |
|---|---|---|
| 1 | Title or destination | "Travelshook booking" |
| 2 | Dates, such as "10 to 20 Feb 2027" | "Dates to be confirmed" |
| 3 | Status, as icon plus word | "Status unavailable. Contact us" |
| 4 | Price with currency | "Price to be confirmed", never "£0.00" |
| 5 | Reference, can be copied | Hide the row |

The whole card is one tap target that opens the detail screen. Status is never shown by colour alone.

### Enquiry form

Three forms in v1: **Umrah**, **Holiday** and **Flight**. The customer picks one, then fills it in. Fields, labels and rules are in [ARCHITECTURE.md section 11](ARCHITECTURE.md#11-enquiry-forms).

| State | Looks like | Actions |
|---|---|---|
| Start | "Send us an enquiry", with Umrah, Holiday and Flight | Choose one |
| Filling in | Form, with errors beside each field | Send, Discard |
| Sending | Button shows progress and cannot be tapped again | None |
| Sent | "Thanks, we've received your enquiry. We'll contact you soon." | Done |
| Sent, logged in | Same message, then an **Enquiry submitted** card on the dashboard with the type, destination and date sent | Done |
| Too many, 429 | "Please wait a minute, then try again. Your details are still here." | Try again, Contact us |
| Not sent | "We couldn't send your enquiry. Your details are still here." | Try again, Contact us |
| Not sure, after a timeout | "We're not sure this was sent. Contact us to check, or send it again." | Send again, Contact us |

- Reached from the login screen as well as the dashboard, so someone without an account can use it.
- If the customer is logged in, fill in the details we already know and let them change them.
- Discard asks for confirmation only if something was entered.
- Never show "sent" until the server has accepted it.
- One column on a phone, with the right keyboard for each field (email, phone, number).
- Never show "Enquiry submitted" as a booking or as confirmed. It only means the team has been emailed.

### Home landing page

The job: show what TravelShook sells, and make it easy to open a trip or contact the team. It follows the website's order and menu names.

| Order | Section | Notes |
|---|---|---|
| 1 | Hero | Name, contact button and the carousel below. No photos until licensed ones are supplied |
| 2 | Search | Filters the page as you type. Stays at the top while scrolling |
| 3 | Menu | Flights, Holidays, Hajj & Umrah, City breaks, Top destinations |
| 4 | Popular destinations | Picture cards that scroll sideways |
| 5 | Umrah packages | Outlined cards with the Makkah and Madinah nights side by side. Only the first has a picture |
| 6 | Latest deals | Rows with a small picture. The saving is worked out from the two prices |
| 7 | Flights from the UK | Text rows |
| 8 | Simple booking process | The website's five steps, then the page's one orange button |
| 9 | Before you book | Says that trips and prices are examples. The price basis, ATOL and FCDO notes are drafts: hidden unless the app starts with `--dart-define=HOME_DRAFT_NOTICES=true`, and `[CONFIRM]` with the company first |

| State | Shows | Action |
|---|---|---|
| Loading | Still grey shapes in the final layout. Hero, search and menu already work | None |
| Empty | "No trips to show right now" | Contact us |
| Error | "We couldn't load our trips" | Try again |
| Offline | "You're offline" | Try again |
| Refresh failed | Old trips stay, with a "Couldn't refresh" message | Pull again |
| No search match | "No trips match “...”" | Clear search |

**Carousel.** Four slides, Umrah first, then World travel, Summer vacations and City breaks. Each has a title, one line, short facts, a price and one button.

- Moves on every 6 seconds. Waits while touched, scrolled off screen, on a hidden tab, in the background, or paused with the button.
- Never moves by itself with reduced motion or a screen reader. The arrows then jump straight to the next slide.
- At large text sizes the drawn scene is left out, so the words have the full width.

**Press feedback.** Pressing a card fades a dark tint and an arrow over its picture. No shadows, blur or `Opacity` layers.

**Photos.** `TripPicture` decodes a photo at the size it is shown and keeps the drawn scene until it is ready. No photos are used yet.

**Motion.** Loading fades into content, the hero folds away when search opens, and press feedback fades: 200 ms each. Slides and scrolling to the top take 400 ms. All are instant when the phone is set to reduce motion. The carousel is the only thing that moves without being asked.

### Bottom bar

Home, Flights, Hajj & Umrah and Deals. Links on Home that match a tab switch to it. Tapping Home again closes search and goes to the top. The back button returns to Home before leaving the app. Tabs without a page yet say so and offer a way back.

## 7. Screen states

Every data screen must have all of these before its task is complete.

| State | Shows | Action |
|---|---|---|
| **Loading, first time** | Grey placeholder cards in the final layout | None |
| **Refreshing** | Existing content stays, small progress indicator | None |
| **Data** | Content | Pull to refresh |
| **Empty** | "No bookings yet. If you've booked with us, add it with your reference number." | Add a booking, Send an enquiry |
| **Error** | "We couldn't load your bookings." | Try again |
| **Refresh failed** | Old content stays, with "Couldn't refresh" | Try again |
| **Offline** | "You're offline. Check your connection." | Try again |
| **Session ended (401)** | Login screen with "Please log in again to continue." | Log in |
| **Email not verified** | "Confirm your email" with the address partly hidden | Send again, Use another account |

## 8. Wording

- Say what happened and what to do next. No codes, no "Oops".
- Use "booking reference" on screen, not `refNumber`.
- UK spelling, dates as "10 Feb 2027", prices as "£1,250.00". On cards that advertise a price, leave out the pence when they are zero: "From £389 pp".
- A failed lookup always reads: "We couldn't find a booking with those details." It never hints that the booking exists but belongs to someone else.
