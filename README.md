# Rick & Morty — Character Explorer

A dark-themed Flutter app powered by the public [Rick and Morty API](https://rickandmortyapi.com/), designed around smooth motion, resilient networking, and clean, maintainable architecture.

---

## Features

- **Spotlight Fanned Carousel** — An interactive, auto-playing card deck with depth-sorted z-ordering, `bottomCenter` fan rotation, and an ambient radial glow that shifts with the active character.
- **Curated Home Feed** — Keeps the home screen focused with a 6-card spotlight deck and a shuffled 6-item **More Characters** preview row (tap **See all** for the full directory).
- **All Characters Directory** — Full vertical `ListView.builder` with lazy-loaded infinite scroll and pull-to-refresh.
- **Debounced Search & Status Filters** — Filter by `All`, `Alive`, `Dead`, or `Unknown`, and search by name with automatic keyboard dismissal when tapping outside the input.
- **Cinematic Detail Screen** — Full-bleed hero header with custom `Hero` flight transitions, status, species, gender, origin, episode count, generated character bio, and quick navigation to related characters.
- **Shimmer & State Handling** — Translucent frosted shimmer placeholders across both screens and individual portraits, clean empty states, and floating offline/error toasts with one-tap retry.
- **Consistent Typography** — Bundled `SF Pro Display` (`Regular` & `Bold`) so typography matches across both iOS and Android.

---

## Engineering Highlights (How It's Handled)

### Lazy Loading & Pagination
Rather than fetching all 800+ characters upfront, `AllCharactersScreen` streams pages on demand through a `ScrollController` attached to `ListView.builder`:
- **Pre-fetch threshold** — Triggers `loadMore()` when the user scrolls within `320px` of the bottom so the next page feels seamless.
- **In-flight & end-of-list guards** — Prevents duplicate requests while a page is already loading (`isLoadingMore`) or when `info.next` is `null` (`hasNextPage`).
- **Smooth feedback** — Appends new items in place without resetting scroll position, displays a compact footer spinner while fetching, and shows an end-of-list indicator once every character is loaded.
- **Error resilience** — If a pagination request fails, already-loaded characters stay visible while a floating toast surfaces the error with a retry action.

### Debounced Search & Race-Condition Protection
- Typing in the search bar is debounced by **`380ms`** in `CharactersNotifier` to avoid unnecessary API calls on every keystroke.
- Each request increments a **`_requestId` counter**; if an older, slower response resolves after a newer query, it is discarded instead of overwriting fresh UI state.
- The Rick and Morty API returns `404` when a query matches zero characters—the service maps `404` to an empty `CharacterResponse` instead of treating it as a crash or network error.

### Custom Animations (Zero Animation Packages)
- **Depth-sorted fanned carousel (`FeaturedCarousel`)** — Built with a `Stack`, circular shortest-path offsets, and `Alignment.bottomCenter` rotation pivot so cards always stay symmetrically fanned with proper z-ordering (no `PageView` overlap glitches).
- **Route-aware autoplay** — Waits until after the first frame (`addPostFrameCallback`), pauses automatically while dragging, and pauses when another screen is pushed on top (`ModalRoute.isCurrent` / `TickerMode`).
- **Seamless `Hero` transition (`flightShuttleBuilder`)** — Interpolates both corner radius (`28` → `0`) and gradient scrim opacity in lockstep so the dark shade never snaps on landing.

### Shimmer & Loading UX
- A single lightweight `Shimmer` widget (`ShaderMask` + sweeping gradient) powers the Home skeleton, the All Characters skeleton, **and** individual `CharacterAvatar` placeholders while network images load—no external shimmer library needed.
- Translucent frosted tones allow the dynamic ambient radial glow to bleed right through the loading skeletons.

---

## Things Done Differently

- **Chose `http` over `dio`** — For a single read-only public endpoint with no auth or interceptors, `http` keeps the dependency graph minimal, fast, and easy to mock with `MockClient` in unit tests.
- **Skipped bloated UI/carousel libraries** — Writing the fanned deck, shimmer sweep, and floating toast directly in Flutter gives exact control over geometry, z-ordering, and 60fps performance with zero third-party maintenance risk.
- **Centralized constants & design tokens** — All UI copy, filter options, API endpoints, and color palettes live in `lib/core/` (`AppConstants` & `AppTheme`) for easy refactoring and localization.
- **Riverpod 3 with clean DI** — `http.Client`, `RickAndMortyService`, and state notifiers are all provided via Riverpod, making widget and unit tests deterministic with simple overrides.
- **Subtle polish details** — Cached shuffle on the home screen's **More Characters** row (so swiping the carousel never re-shuffles cards), distinct `Hero` tags per entry point (so pressing Back always returns to the exact tapped card), and global tap-to-dismiss keyboard handling in `MaterialApp.builder`.

---

## Project Structure

```text
lib/
├── core/         # Constants, UI strings, and theme/color palettes
├── models/       # Character, PageInfo, and CharacterResponse models
├── providers/    # Riverpod providers (characters feed, search, filters, theme)
├── screens/      # Home, All Characters, and Character Detail screens
├── services/     # Rick and Morty API client and connectivity check
├── widgets/      # Reusable UI components (carousel, shimmer, skeletons, toast)
└── main.dart     # App entry point & global keyboard-dismiss wrapper
```

---

## Getting Started

Prerequisites: **Flutter SDK** (`flutter doctor` to verify your setup).

```bash
git clone https://github.com/ChubiMoses/rickmot.git
cd rickmot
flutter pub get
flutter run
```

---

## Testing & Verification

```bash
flutter analyze
flutter test
```

- **Unit tests** (`test/rick_and_morty_service_test.dart`): JSON parsing, query parameter handling, `'All'` filter omission, `404` empty response mapping, `500` server errors, and `SocketException` handling.
- **Widget tests** (`test/widget_test.dart`): Shimmer → live API rendering and offline toast feedback using Riverpod provider overrides.

---

## Building the Release APK

```bash
flutter build apk --release
```

Output location:

```text
build/app/outputs/flutter-apk/app-release.apk
```
