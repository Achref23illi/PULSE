//
//  ImageCatalog.swift
//  PULSE
//
//  ─────────────────────────────────────────────────────────────────────
//  HOW TO USE
//  ─────────────────────────────────────────────────────────────────────
//
//  Every image the app needs has a slot here with:
//    • `prompt`   — paste this verbatim into Gemini Nano Banana / Antigravity.
//    • `size`     — recommended generation size (px).
//    • `aspect`   — width/height ratio, used by SwiftUI when rendering.
//    • `mood`     — fallback gradient if no image is set yet.
//    • `url`      — optional remote URL (Antigravity output, S3, GitHub raw, etc).
//    • `asset`   — optional Asset Catalog name (drop into Assets.xcassets).
//
//  Workflow:
//    1. Open Antigravity / Nano Banana.
//    2. Find the slot you want, copy its `prompt`, request the size shown.
//    3. Either:
//         a) Host the image (Drive public link, S3, GitHub raw) and paste the
//            URL into `url` for that slot, OR
//         b) Drag the file into `Assets.xcassets` and put its name in `asset`.
//    4. Build & run — the app picks it up automatically.
//
//  Anywhere PULSE used to render a `PhotoPlaceholder(mood: ...)`, you can
//  use `CatalogImage(.heroPush)` or `CatalogImage(.exerciseBenchPress)` and
//  it will resolve in this priority order: url → asset → gradient fallback.
//
//  ─────────────────────────────────────────────────────────────────────
//  ART DIRECTION FOR EVERY PROMPT
//  ─────────────────────────────────────────────────────────────────────
//  PULSE is editorial, not motivational. Match Apple Fitness+ TV spots and
//  Whoop campaigns — not stock fitness sites. Keep this in every prompt:
//
//    • Cinematic editorial photography, dark muted palette, deep shadows
//    • One subject, single hard rim light from upper-left, soft fill
//    • Athletic but not flexed-out — show focus, not pose
//    • Background: blurred matte black or brushed concrete; subtle grain
//    • No bright neon, no logos, no text, no smiles to camera
//    • Slight desaturation — color grade leaning blue-black with warm skin
//    • 35mm film look, shallow depth of field, sharp on the eyes/hands
//    • Subjects clothed in plain blacks/greys, no branding visible
//
//  ─────────────────────────────────────────────────────────────────────
//

import SwiftUI

// MARK: - Slot definition

struct ImageSlot {
    let id: String
    let prompt: String
    let size: String       // suggested generation size, e.g. "1280×720"
    let aspect: Double     // width / height
    let mood: PhotoMood    // gradient fallback
    var url: String? = nil
    var asset: String? = nil
}

// MARK: - Catalog

/// Every image the app references. Add new entries here, then use
/// `CatalogImage(.someCase)` in SwiftUI.
enum AppImage: String, CaseIterable, Hashable {

    // ── Onboarding goal cards (3 large vertical cards on goal-selection screen)
    case onboardStrength
    case onboardEndurance
    case onboardRecovery

    // ── Today / hero session card (one per workout mood)
    case heroPush
    case heroPull
    case heroLegs
    case heroCardio
    case heroRecovery

    // ── Live workout cinematic backgrounds
    case liveWorkoutBench
    case liveWorkoutSquat
    case liveWorkoutDeadlift
    case liveWorkoutRun

    // ── Exercise library photos (one per exercise in MockData.exercises)
    case exerciseBenchPress
    case exerciseFrontSquat
    case exerciseRomanianDL
    case exercisePullUp
    case exerciseOverheadPress
    case exerciseWalkingLunge
    case exerciseInclineDB
    case exerciseTricepsExtension
    case exerciseRearDeltFly
    case examplePlank

    // ── Programs (4-week plan covers)
    case program531
    case programHybrid
    case programHypertrophy
    case programRecovery

    // ── Friends / avatars (round portraits)
    case avatarHenry
    case avatarTina
    case avatarMarcus
    case avatarSara
    case avatarDiego
    case avatarSelf

    // ── Misc
    case paywallHero
    case completionHero

    // MARK: Resolution

    var slot: ImageSlot {
        switch self {

        // ── Onboarding ────────────────────────────────────────────────
        case .onboardStrength:
            return .init(
                id: "onboard-strength",
                prompt: """
                Cinematic editorial portrait of a strong athlete loading a barbell with chalked hands, side angle, hands and forearms in focus, single hard rim light from upper-left, deep matte black gym background with subtle film grain, color graded blue-black with warm skin tones, no text, no logos, 35mm shallow depth of field. Mood: quiet strength, gravity, intent.
                """,
                size: "1024×1280",
                aspect: 1024.0 / 1280.0,
                mood: .iron
            )

        case .onboardEndurance:
            return .init(
                id: "onboard-endurance",
                prompt: """
                Cinematic editorial portrait of a runner mid-stride on a wet road at dawn, breath visible in cold air, motion blur on the legs but sharp on the eyes, single rim light from behind catching fog, dark slate-blue gradient sky, no skyline detail, 35mm shallow depth of field, subtle grain, no text, no logos. Mood: stamina, isolation, distance.
                """,
                size: "1024×1280",
                aspect: 1024.0 / 1280.0,
                mood: .stride
            )

        case .onboardRecovery:
            return .init(
                id: "onboard-recovery",
                prompt: """
                Cinematic editorial portrait of an athlete sitting cross-legged on a bench post-workout, towel around neck, eyes closed, breath slow, soft daylight from a high window, deep green-black background with hints of warm wood, color graded cool with warm skin, no text, no logos, 35mm shallow depth of field. Mood: stillness, adaptation, listening to the body.
                """,
                size: "1024×1280",
                aspect: 1024.0 / 1280.0,
                mood: .recover
            )

        // ── Hero session photos (used on Home + Schedule + Programs) ──
        case .heroPush:
            return .init(
                id: "hero-push",
                prompt: """
                Cinematic editorial wide shot of a bench press setup in a dark gym, athlete unracking the bar from a low side angle, plates blurred in foreground, single hard light raking across the chest and shoulders, color graded blue-black with warm skin tones, deep shadows, 35mm shallow depth of field, no text, no logos. Mood: deliberate, controlled push.
                """,
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .bench
            )

        case .heroPull:
            return .init(
                id: "hero-pull",
                prompt: """
                Cinematic editorial wide shot of an athlete mid-pull-up against a textured concrete wall, view from below and slightly behind, lats and back in sharp focus, lit by a single hard side light, color graded cool with warm skin, deep shadows, no text, no logos, 35mm shallow depth of field. Mood: tension, vertical effort.
                """,
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .iron
            )

        case .heroLegs:
            return .init(
                id: "hero-legs",
                prompt: """
                Cinematic editorial wide shot of an athlete in the bottom of a front squat, low side angle, plates and bar in soft focus, quads and core in sharp focus, single hard rim light from upper-left, dark concrete gym, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field. Mood: ground force, vertical effort.
                """,
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .iron
            )

        case .heroCardio:
            return .init(
                id: "hero-cardio",
                prompt: """
                Cinematic editorial wide shot of an athlete on a rower or assault bike at low light, motion blur on the chain or fan, sweat-lit collar bones, single hard rim light from behind, dark warehouse interior, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field. Mood: sustained effort, steady output.
                """,
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .stride
            )

        case .heroRecovery:
            return .init(
                id: "hero-recovery",
                prompt: """
                Cinematic editorial wide shot of an athlete foam-rolling on a dark mat, low angle, hands flat on the floor, soft daylight from a side window catching dust in air, dark green-black palette, sharp focus on hands and shoulders, color graded cool with warm skin, no text, no logos, 35mm shallow depth of field. Mood: deliberate decompression.
                """,
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .recover
            )

        // ── Live workout cinematic backgrounds ────────────────────────
        case .liveWorkoutBench:
            return .init(
                id: "live-bench",
                prompt: """
                Cinematic 9:19 vertical photograph of a barbell loaded for bench press in a dark gym, viewed from foot of the bench, plates in soft bokeh, single hard rim light from upper-left, deep shadows, color graded blue-black with warm skin, atmospheric haze, no text, no logos, 35mm shallow depth of field. Mood: pre-set focus.
                """,
                size: "1170×2532",
                aspect: 1170.0 / 2532.0,
                mood: .bench
            )

        case .liveWorkoutSquat:
            return .init(
                id: "live-squat",
                prompt: """
                Cinematic 9:19 vertical photograph of a barbell racked at squat height in a dark gym, low angle looking up at the bar, plates in soft bokeh, single hard rim light from above, deep shadows, color graded blue-black with warm skin, atmospheric haze, no text, no logos, 35mm shallow depth of field. Mood: gravity, weight.
                """,
                size: "1170×2532",
                aspect: 1170.0 / 2532.0,
                mood: .iron
            )

        case .liveWorkoutDeadlift:
            return .init(
                id: "live-deadlift",
                prompt: """
                Cinematic 9:19 vertical photograph of a deadlift bar loaded with steel plates on a black rubber gym floor, top-down 3/4 angle, chalk dust visible, single hard rim light from upper-left, color graded blue-black with warm skin, atmospheric haze, no text, no logos, 35mm shallow depth of field. Mood: tension, before the lift.
                """,
                size: "1170×2532",
                aspect: 1170.0 / 2532.0,
                mood: .plate
            )

        case .liveWorkoutRun:
            return .init(
                id: "live-run",
                prompt: """
                Cinematic 9:19 vertical photograph of a wet asphalt road at dawn with a single runner's silhouette in the distance, motion blur, fog, low warm streetlight catching puddles, color graded blue-black with warm highlights, no text, no logos, 35mm shallow depth of field. Mood: solitude, distance.
                """,
                size: "1170×2532",
                aspect: 1170.0 / 2532.0,
                mood: .stride
            )

        // ── Exercise library (square, used in 2-up grid) ──────────────
        case .exerciseBenchPress:
            return .init(
                id: "ex-bench-press",
                prompt: "Cinematic editorial square photograph of an athlete pressing a barbell, low side angle, hands and bar in sharp focus, deep matte black gym background, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field, subtle grain.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .bench
            )

        case .exerciseFrontSquat:
            return .init(
                id: "ex-front-squat",
                prompt: "Cinematic editorial square photograph of an athlete at the bottom of a front squat, elbows high, low side angle, dark concrete gym, single hard rim light from upper-left, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .iron
            )

        case .exerciseRomanianDL:
            return .init(
                id: "ex-romanian-dl",
                prompt: "Cinematic editorial square photograph of an athlete mid-rep of a Romanian deadlift, bar at knee height, side angle, hamstrings under tension, dark concrete gym, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .plate
            )

        case .exercisePullUp:
            return .init(
                id: "ex-pull-up",
                prompt: "Cinematic editorial square photograph of an athlete at the top of a pull-up against a textured concrete wall, view from below and slightly behind, lats in focus, single hard side light, color graded cool with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .iron
            )

        case .exerciseOverheadPress:
            return .init(
                id: "ex-ohp",
                prompt: "Cinematic editorial square photograph of an athlete pressing a barbell overhead, low front angle, shoulders and core in focus, dark gym, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .bench
            )

        case .exerciseWalkingLunge:
            return .init(
                id: "ex-lunge",
                prompt: "Cinematic editorial square photograph of an athlete in the bottom of a walking lunge holding dumbbells, side angle, dark gym floor, single hard side light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .stride
            )

        case .exerciseInclineDB:
            return .init(
                id: "ex-incline-db",
                prompt: "Cinematic editorial square photograph of an athlete pressing dumbbells on an incline bench, side angle, chest and arms in focus, dark gym, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .bench
            )

        case .exerciseTricepsExtension:
            return .init(
                id: "ex-triceps",
                prompt: "Cinematic editorial square photograph of an athlete doing an overhead triceps extension with a dumbbell, side angle, triceps in focus, dark concrete gym, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .iron
            )

        case .exerciseRearDeltFly:
            return .init(
                id: "ex-rear-delt",
                prompt: "Cinematic editorial square photograph of an athlete doing a rear delt fly with light dumbbells, bent over, side angle, upper back in focus, dark gym, single hard rim light, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .iron
            )

        case .examplePlank:
            return .init(
                id: "ex-plank",
                prompt: "Cinematic editorial square photograph of an athlete in a forearm plank on a dark mat, side angle, focused expression, dark gym, single hard rim light from above, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "1024×1024",
                aspect: 1.0,
                mood: .recover
            )

        // ── Program covers (4-week plan hero cards) ───────────────────
        case .program531:
            return .init(
                id: "program-531",
                prompt: "Cinematic editorial wide photograph of a barbell on the floor with steel plates and chalk dust, dark gym, single hard rim light from upper-left, deep shadows, color graded blue-black with warm tones, no text, no logos, 35mm shallow depth of field. Mood: discipline, periodisation.",
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .iron
            )

        case .programHybrid:
            return .init(
                id: "program-hybrid",
                prompt: "Cinematic editorial wide photograph of a runner's silhouette on a dark city street at dawn, kettlebell visible in soft foreground bokeh, color graded blue-black with warm streetlight, no text, no logos, 35mm shallow depth of field. Mood: hybrid athlete, lift + run.",
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .stride
            )

        case .programHypertrophy:
            return .init(
                id: "program-hypertrophy",
                prompt: "Cinematic editorial wide photograph of dumbbells racked on a black rubber rack in a dark gym, side angle, single hard rim light, color graded blue-black with warm tones, no text, no logos, 35mm shallow depth of field. Mood: volume, repetition.",
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .bench
            )

        case .programRecovery:
            return .init(
                id: "program-recovery",
                prompt: "Cinematic editorial wide photograph of a yoga mat, foam roller, and water bottle on a dark wood floor, soft daylight from a high window, color graded green-black with warm wood, no text, no logos, 35mm shallow depth of field. Mood: deliberate rest.",
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .recover
            )

        // ── Avatars (used by Friends + Profile) ────────────────────────
        case .avatarHenry:
            return .init(
                id: "avatar-henry",
                prompt: "Cinematic editorial round portrait of a male athlete in his early 30s, short dark hair, calm direct gaze just off-camera, plain charcoal shirt, single hard rim light from upper-left, deep matte background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "512×512",
                aspect: 1.0,
                mood: .iron
            )

        case .avatarTina:
            return .init(
                id: "avatar-tina",
                prompt: "Cinematic editorial round portrait of a female athlete in her late 20s, dark hair tied back, calm direct gaze just off-camera, plain dark grey shirt, single hard rim light from upper-left, deep matte background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "512×512",
                aspect: 1.0,
                mood: .stride
            )

        case .avatarMarcus:
            return .init(
                id: "avatar-marcus",
                prompt: "Cinematic editorial round portrait of a male athlete in his late 30s, beard, calm direct gaze, plain black shirt, single hard rim light from upper-left, deep matte background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "512×512",
                aspect: 1.0,
                mood: .plate
            )

        case .avatarSara:
            return .init(
                id: "avatar-sara",
                prompt: "Cinematic editorial round portrait of a female athlete in her early 30s, long dark hair, calm direct gaze, plain dark green shirt, single hard rim light from upper-left, deep matte background, color graded green-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "512×512",
                aspect: 1.0,
                mood: .recover
            )

        case .avatarDiego:
            return .init(
                id: "avatar-diego",
                prompt: "Cinematic editorial round portrait of a male athlete in his late 20s, short dark curly hair, calm direct gaze, plain dark grey shirt, single hard rim light from upper-left, deep matte background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field.",
                size: "512×512",
                aspect: 1.0,
                mood: .iron
            )

        case .avatarSelf:
            return .init(
                id: "avatar-self",
                prompt: "Cinematic editorial round portrait of a male athlete in his late 20s with short dark hair and a calm, focused expression, looking just past the camera, plain charcoal shirt, single hard rim light from upper-left, deep matte black background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field. Use as the user's avatar.",
                size: "512×512",
                aspect: 1.0,
                mood: .recover
            )

        // ── Misc ──────────────────────────────────────────────────────
        case .paywallHero:
            return .init(
                id: "paywall-hero",
                prompt: "Cinematic editorial 9:16 vertical photograph of an athlete viewed from behind looking out a window at a dark city, soft warm rim light catching the shoulder, charcoal hoodie, color graded blue-black with warm skin, atmospheric haze, no text, no logos, 35mm shallow depth of field. Mood: investing in yourself.",
                size: "1170×2080",
                aspect: 1170.0 / 2080.0,
                mood: .recover
            )

        case .completionHero:
            return .init(
                id: "completion-hero",
                prompt: "Cinematic editorial wide photograph of an athlete sitting on a gym floor leaning against a rack post-workout, towel over shoulder, low angle, single hard rim light from upper-left, dark concrete background, color graded blue-black with warm skin, no text, no logos, 35mm shallow depth of field. Mood: earned stillness.",
                size: "1280×720",
                aspect: 1280.0 / 720.0,
                mood: .recover
            )
        }
    }
}

// MARK: - Catalog overrides
//
// Paste your generated URLs / asset names here. This is the ONE place you
// edit when an image lands. The catalog reads from this dictionary first.
//
// Examples:
//   AppImage.heroPush.rawValue:           .url("https://example.com/heroPush.png")
//   AppImage.exerciseBenchPress.rawValue: .asset("ExerciseBenchPress")
//
// Anything not listed here falls back to the gradient PhotoPlaceholder for
// that slot's `mood`.
//
enum ImageSource {
    case url(String)
    case asset(String)
}

enum ImageCatalog {
    static let overrides: [String: ImageSource] = [
        // ↓ Empty placeholder so the dictionary literal is well-formed even if
        //   every other entry stays commented out. Safe to leave or remove.
        "_placeholder": .url(""),

        // —— Onboarding ——
        AppImage.onboardStrength.rawValue:  .asset("onboard_strength"),
        AppImage.onboardEndurance.rawValue: .asset("onboard_endurance"),
        AppImage.onboardRecovery.rawValue:  .asset("onboard_recovery"),

        // —— Hero session ——
        AppImage.heroPush.rawValue:    .asset("hero_push"),
        AppImage.heroPull.rawValue:    .asset("hero_pull"),
        AppImage.heroLegs.rawValue:    .asset("hero_legs"),
        AppImage.heroCardio.rawValue:  .asset("hero_cardio"),
        AppImage.heroRecovery.rawValue:.asset("hero_recovery"),

        // —— Live workout ——
        AppImage.liveWorkoutBench.rawValue:    .asset("live_workout_bench"),
        AppImage.liveWorkoutSquat.rawValue:    .asset("live_workout_squat"),
        AppImage.liveWorkoutDeadlift.rawValue: .asset("live_workout_deadlift"),
        AppImage.liveWorkoutRun.rawValue:      .asset("live_workout_run"),

        // —— Exercises ——
        AppImage.exerciseBenchPress.rawValue:       .asset("ex_bench_press"),
        AppImage.exerciseFrontSquat.rawValue:       .asset("ex_front_squat"),
        AppImage.exerciseRomanianDL.rawValue:       .asset("ex_romanian_dl"),
        AppImage.exercisePullUp.rawValue:           .asset("ex_pull_up"),
        AppImage.exerciseOverheadPress.rawValue:    .asset("ex_ohp"),
        AppImage.exerciseWalkingLunge.rawValue:     .asset("ex_lunge"),
        AppImage.exerciseInclineDB.rawValue:        .asset("ex_incline_db"),
        AppImage.exerciseTricepsExtension.rawValue: .asset("ex_triceps"),
        AppImage.exerciseRearDeltFly.rawValue:      .asset("ex_rear_delt"),
        AppImage.examplePlank.rawValue:             .asset("ex_plank"),

        // —— Programs ——
        AppImage.program531.rawValue:          .asset("program_531"),
        AppImage.programHybrid.rawValue:       .asset("program_hybrid"),
        AppImage.programHypertrophy.rawValue:  .asset("program_hypertrophy"),
        AppImage.programRecovery.rawValue:     .asset("program_recovery"),

        // —— Avatars ——
        AppImage.avatarHenry.rawValue:  .asset("avatar_henry"),
        AppImage.avatarTina.rawValue:   .asset("avatar_tina"),
        AppImage.avatarMarcus.rawValue: .asset("avatar_marcus"),
        AppImage.avatarSara.rawValue:   .asset("avatar_sara"),
        AppImage.avatarDiego.rawValue:  .asset("avatar_diego"),
        AppImage.avatarSelf.rawValue:   .asset("avatar_self"),

        // —— Misc ——
        AppImage.paywallHero.rawValue:    .asset("paywall_hero"),
        AppImage.completionHero.rawValue: .asset("completion_hero"),
    ]

    static func source(for image: AppImage) -> ImageSource? {
        overrides[image.rawValue]
    }
}

// MARK: - SwiftUI helper

/// Renders an image from the catalog, falling back to the gradient `PhotoMood`
/// placeholder until a URL/asset is wired up. Use this anywhere a real photo
/// is desired:
///
///     CatalogImage(.heroPush)
///         .frame(height: 280)
///         .clipShape(RoundedRectangle(cornerRadius: 28))
///
struct CatalogImage: View {
    let image: AppImage

    init(_ image: AppImage) {
        self.image = image
    }

    var body: some View {
        let slot = image.slot
        Group {
            switch ImageCatalog.source(for: image) {
            case .url(let raw):
                if let url = URL(string: raw) {
                    AsyncImage(url: url, transaction: Transaction(animation: .easeOut(duration: 0.25))) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .failure:
                            fallback(slot)
                        case .empty:
                            ZStack {
                                fallback(slot)
                                ProgressView().tint(.white.opacity(0.6))
                            }
                        @unknown default:
                            fallback(slot)
                        }
                    }
                } else {
                    fallback(slot)
                }

            case .asset(let name):
                Image(name)
                    .resizable()
                    .scaledToFill()

            case .none:
                fallback(slot)
            }
        }
        .accessibilityHidden(true) // these are decorative — labels live on parent views
    }

    private func fallback(_ slot: ImageSlot) -> some View {
        PhotoPlaceholder(mood: slot.mood) { Color.clear }
    }
}
