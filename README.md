# PULSE

Native iOS AI trainer. SwiftUI · iOS 17+ · `@Observable` · SwiftData · Swift Charts.

## Requirements

- macOS 14.5+
- Xcode 15.4+ (Xcode 16 recommended for Swift 5.10 + ProMotion previews)
- iOS 17.0 deployment target
- An Apple Developer team for code signing (set in Xcode → target → Signing & Capabilities)

## Run

1. Open `PULSE.xcodeproj` in Xcode.
2. Select the `PULSE` scheme and an iPhone 16 Pro simulator (or a real device).
3. ⌘R to build and run.

The app currently shows a black screen with the wordmark. That's Phase 0 done.

## Project layout

```
PULSE/
├── App/             — entry point, root navigation, environment setup
├── Core/
│   ├── DesignSystem — tokens (colors, typography, spacing, radii, motion) + components
│   ├── AI           — AI signature visual + Claude client + voice coach
│   ├── Haptics      — single Haptics helper
│   └── Persistence  — SwiftData container setup
├── Features/        — one folder per feature (Onboarding, Home, Coach, Workout, ...)
├── Models/          — domain models shared across features
└── Resources/       — fonts and other bundled assets
```

## Configuration

API keys (Claude, etc.) are read from a gitignored `Config.xcconfig`. A template
will be provided as `Config.example.xcconfig` when the AI client lands (Phase 6).

## Tooling

- **SwiftLint:** `.swiftlint.yml` at the repo root. Install via `brew install swiftlint`.
  Add a "Run Script" build phase to lint on each build (we'll wire this up in a later phase
  once the design system stabilises so we don't fight the linter on incomplete code).

## Architecture

MV with `@Observable` (Apple's modern recommendation), not MVVM. State lives in
`@Observable` classes owned by views via `@State` or injected via `@Environment`.
Async/await everywhere; no Combine in new code.

## Phases

The project is being built in 11 numbered phases (0 through 10). See the
implementation brief for the full plan. Each phase ends with an explicit
"Add these files to the Xcode target" checklist.
