# Task Breakdown — Wuthering Waves Convene Simulator & Luck Evaluation App

Version: 1.0  
Target: CODEX implementation planning  
Platform: Flutter iOS App  
Primary Goal: Build an iOS-first Flutter app that fetches current Wuthering Waves banners, simulates pulls, evaluates risk, and presents summon animations with a reliable local-first architecture.

---

## 1. Execution Strategy

Build the project in small, reliable phases.

Priority order:
1. Bootstrap app structure
2. Implement core data models
3. Implement local fallback banner feed
4. Implement summon simulation engine
5. Build simulator UI
6. Add live banner fetch adapters and cache
7. Build risk evaluator
8. Add animation system
9. Add polish, testing, and debug tools

Important constraints:
- No backend services
- No account/login system
- All app state is local-first
- Live banner fetching must degrade gracefully to cache and bundled data
- Rules must be configurable and testable

---

## 2. Milestone Overview

### Milestone 1 — Project Bootstrap
Goal: Create runnable Flutter project skeleton with clean architecture.

### Milestone 2 — Banner Feed Foundation
Goal: Load current banner data from bundled JSON and display it.

### Milestone 3 — Simulation Engine
Goal: Implement pity, guarantee, single pull, and ten-pull logic.

### Milestone 4 — Simulator UI
Goal: Build the main summon experience and session state flow.

### Milestone 5 — Live Banner Fetch + Cache
Goal: Auto-refresh current banner data from source adapters.

### Milestone 6 — Risk Evaluator
Goal: Add Monte Carlo estimation and recommendation summary.

### Milestone 7 — Animation Layer
Goal: Add rarity-based summon animation playback with skip/fast mode.

### Milestone 8 — QA + Polish
Goal: Improve reliability, test coverage, UX edge cases, and demo readiness.

---

## 3. Detailed Task Breakdown

# Milestone 1 — Project Bootstrap

## 1.1 Create Flutter project baseline
- Initialize Flutter app
- Configure iOS target
- Confirm run on iOS simulator
- Set app name and bundle display name

**Deliverable:** Clean Flutter project that launches successfully on iOS simulator.

## 1.2 Add core dependencies
Add and configure:
- flutter_riverpod
- go_router
- dio
- freezed_annotation
- json_annotation
- intl
- cached_network_image
- video_player
- lottie
- shared_preferences
- collection
- fl_chart

**Deliverable:** `pubspec.yaml` updated and project compiles.

## 1.3 Create folder structure
Create:
```text
lib/
  app/
  core/
    constants/
    networking/
    storage/
    utils/
  features/
    banners/
      data/
      domain/
      presentation/
    simulator/
      data/
      domain/
      presentation/
    evaluator/
      domain/
      presentation/
    animation/
      domain/
      presentation/
    settings/
```

**Deliverable:** Directory structure in place.

## 1.4 App shell and routing
- Create `main.dart`
- Create app root widget
- Configure `go_router`
- Add placeholder pages:
  - Home
  - Banner Detail
  - Simulator
  - Evaluator
  - Luck Test
  - Settings

**Deliverable:** Navigation between placeholder pages works.

## 1.5 Theme system
- Create dark theme and light theme base
- Default to dark theme for game-like visual tone
- Add basic color constants

**Deliverable:** Theme system available globally.

---

# Milestone 2 — Banner Feed Foundation

## 2.1 Define domain models
Create models for:
- BannerFeed
- Banner
- FeaturedItem
- PityRules
- BannerMedia

Use `freezed` + `json_serializable`.

**Deliverable:** Type-safe serializable models.

## 2.2 Create local fallback JSON
Create bundled JSON file containing:
- version label
- several banner entries
- pity rules
- media placeholders

Store under:
```text
assets/data/fallback_banner_feed.json
```

**Deliverable:** App can load sample/current fallback banner data offline.

## 2.3 Implement local fallback source
Create:
- `LocalFallbackSource implements BannerFeedSource`

Responsibilities:
- load local JSON from assets
- deserialize into normalized models

**Deliverable:** Banner feed can be loaded without network.

## 2.4 Build banner repository abstraction
Create repository interface and implementation:
- `BannerRepository`
- `BannerRepositoryImpl`

Responsibilities:
- fetch current feed
- use source resolution later
- expose feed to UI

**Deliverable:** UI can request current banner feed from repository.

## 2.5 Build Home page current banner UI
Display:
- app title
- version label
- banner cards
- last updated label
- navigation CTA

**Deliverable:** Home screen shows current banners from fallback JSON.

## 2.6 Build Banner Detail page
Display:
- banner name
- banner type
- featured 5★ list
- featured 4★ list
- pity rule summary
- start/end time
- simulate button

**Deliverable:** Banner detail page fully data-driven from model.

---

# Milestone 3 — Simulation Engine

## 3.1 Define simulator state models
Create models for:
- SessionBannerState
- PullResult
- PullBatchResult
- SimulationConfig

**Deliverable:** Session state is formally modeled.

## 3.2 Implement pity logic service
Create pure-domain service:
- `PityEngine`

Responsibilities:
- track pity5
- track pity4
- determine 5★/4★/3★ outcome
- apply hard pity
- apply 10-pull 4★ guarantee

**Deliverable:** Pity logic works in unit-testable form.

## 3.3 Implement featured resolution logic
Create pure-domain service:
- `FeaturedResolver`

Responsibilities:
- limited character 50/50 behavior
- next guaranteed featured after losing 50/50
- limited weapon guaranteed featured behavior

**Deliverable:** Featured vs non-featured resolution is correct.

## 3.4 Implement pull executor
Create:
- `PullExecutor`

Functions:
- run single pull
- run ten-pull
- update session state
- generate pull history entries

**Deliverable:** Single and ten-pull outputs work from session state + banner rules.

## 3.5 Add debug deterministic seed mode
- Allow fixed random seed in debug builds
- Provide seeded random option for reproducible tests

**Deliverable:** Simulation can be reproduced deterministically in debug.

## 3.6 Unit tests for simulation logic
Test cases:
- pity increments correctly
- hard pity triggers correctly
- 4★ guarantee every 10 pulls works
- character 50/50 miss sets guarantee
- guarantee next featured works
- weapon featured logic works

**Deliverable:** Core simulator logic covered by tests.

---

# Milestone 4 — Simulator UI

## 4.1 Build simulator page layout
Show:
- selected banner info
- current pity counters
- featured guarantee status
- single pull button
- ten-pull button
- session result area
- reset session button

**Deliverable:** Main simulator page wired to state.

## 4.2 Pity and state input controls
Allow user to input:
- current pity5
- current pity4
- guaranteed featured toggle

Validate ranges and prevent invalid state.

**Deliverable:** User can configure simulation to match their real account state.

## 4.3 Pull result card components
Create reusable widgets for:
- single result card
- ten-pull result grid
- rarity badge
- featured badge

**Deliverable:** Pull results are clearly visible and visually separated by rarity.

## 4.4 Session history panel
Show current session history:
- recent pulls
- total pulls
- number of 5★ / 4★
- current pity state

**Deliverable:** User can inspect current simulated session.

## 4.5 Reset flow
- Add confirm dialog before reset
- Clear session state only for current banner

**Deliverable:** Reset works safely and predictably.

---

# Milestone 5 — Live Banner Fetch + Cache

## 5.1 Define feed source interface
Create:
```dart
abstract class BannerFeedSource {
  Future<BannerFeed> fetchCurrentFeed();
}
```

**Deliverable:** All feed adapters conform to common API.

## 5.2 Implement cache storage layer
Use `shared_preferences` or lightweight local file storage.

Persist:
- latest successful banner feed JSON
- fetch timestamp

**Deliverable:** App can reuse latest feed offline.

## 5.3 Implement community tracker source
Create best-effort parser for public banner tracker source.

Responsibilities:
- fetch HTML / text
- parse version label
- parse banner names
- parse dates
- normalize into `BannerFeed`

**Deliverable:** App can fetch live-ish current banner data from parseable public source.

## 5.4 Implement official source adapter stub
Create adapter structure for official source.

Responsibilities:
- fetch official page
- attempt parse if stable content exists
- fail gracefully if structure unsupported

**Deliverable:** Official adapter exists even if parser is conservative.

## 5.5 Implement source resolution chain
Order:
1. official source
2. community source
3. cache
4. local fallback

**Deliverable:** Banner repository returns best available feed with graceful fallback.

## 5.6 Add stale data indicator in UI
Show status badges:
- Live
- Cached
- Fallback
- Last updated time

**Deliverable:** User knows freshness of banner data.

## 5.7 Manual refresh action
Add refresh action in settings/debug menu.

**Deliverable:** User can manually trigger feed refresh.

---

# Milestone 6 — Risk Evaluator

## 6.1 Define evaluator input models
Create models:
- ResourceInput
- GoalConfig
- EvaluationResult
- DistributionSummary

**Deliverable:** Evaluation input/output is structured.

## 6.2 Pull budget calculator
Implement helper service to convert user resources into total pulls.

Inputs:
- Astrite count
- Tide count
- optional direct pull count

**Deliverable:** Evaluator can compute available pull budget.

## 6.3 Goal evaluator service
Create pure-domain service:
- `GoalEvaluator`

Supported goals:
- one featured character
- N copies of featured character
- one signature weapon
- character + weapon combo

**Deliverable:** Goal checks are testable and separate from UI.

## 6.4 Monte Carlo simulation engine
Create:
- `MonteCarloRunner`

Modes:
- quick = 1,000 trials
- normal = 10,000 trials
- debug configurable

Outputs:
- success rate
- average pulls needed
- median pulls needed
- p90 pulls needed
- best/worst sampled result

**Deliverable:** Large-scale simulated evaluation works.

## 6.5 Recommendation engine
Create local rule-based text output from probability thresholds.

Labels:
- Safe to pull
- Reasonable risk
- Risky
- Very risky

**Deliverable:** Evaluator returns readable recommendation summary.

## 6.6 Build evaluator page UI
Inputs:
- selected banner
- pity
- guarantee state
- astrite
- tide count
- target goal
- simulation mode

Outputs:
- success probability
- stats cards
- recommendation text
- optional chart

**Deliverable:** User can estimate pull risk before simulating or spending.

## 6.7 Add optional result chart
Use `fl_chart` to show:
- pull count distribution
- success ratio visual

**Deliverable:** Evaluation page has one visual chart for polish.

## 6.8 Unit tests for evaluator
Test:
- pull budget calculation
- goal success detection
- Monte Carlo outputs stay within reasonable range
- recommendation thresholds map correctly

**Deliverable:** Evaluator logic has automated tests.

---

# Milestone 7 — Luck Test

## 7.1 Define luck test logic
Create feature that runs repeated simulations and maps result to score bucket.

Outputs:
- luck grade
- verdict text
- small stat summary

**Deliverable:** Luck test logic implemented.

## 7.2 Build luck test page
UI includes:
- selected live banner
- start test button
- result grade
- verdict copy
- rerun button

**Deliverable:** Playful standalone luck test page.

## 7.3 Add disclaimer text
Clearly state this is entertainment only.

**Deliverable:** No misleading presentation.

---

# Milestone 8 — Animation Layer

## 8.1 Define animation profile model
Create model for:
- trigger
- asset type
- asset path
- duration
- skippable

**Deliverable:** Animation playback is data-driven.

## 8.2 Prepare placeholder assets
Bundle safe local assets for:
- summon start
- 3★ reveal
- 4★ reveal
- 5★ reveal
- ten-pull reveal

Use:
- short MP4 files preferred
- Lottie overlays optional
- GIF fallback allowed if needed

**Deliverable:** Local assets available for animation testing.

## 8.3 Build animation orchestrator
Create service/controller that:
- selects asset by rarity + context
- coordinates playback before showing results
- supports skip
- supports fast mode

**Deliverable:** Simulation and animation connected cleanly.

## 8.4 Integrate video player/Lottie widgets
- support local MP4 playback
- support overlay effects
- ensure transition to result UI is smooth

**Deliverable:** Pull actions show rarity-based media presentation.

## 8.5 Fast mode and accessibility fallback
Add:
- fast mode toggle
- reduce heavy animation path
- skip behavior

**Deliverable:** Animation does not block repeated testing or demo flow.

## 8.6 Manual QA for animation flow
Test:
- single pull animation
- ten-pull animation
- skip timing
- repeated pulls
- banner switch after playback

**Deliverable:** Stable summon presentation.

---

# Milestone 9 — Settings / Debug / Reliability

## 9.1 Settings page
Add controls for:
- refresh banner data
- fast animation mode
- use debug seed mode
- clear cache
- reset all sessions

**Deliverable:** Settings page functional.

## 9.2 Debug panel
Expose:
- current feed source
- last fetch result
- current version label
- active random seed
- parser summary

**Deliverable:** Easier debugging during development.

## 9.3 Error states and empty states
Create polished UI for:
- no network
- parser failed
- no banner data
- evaluator still running

**Deliverable:** App degrades gracefully.

## 9.4 Concurrency safety
Prevent:
- double-triggering pulls during animation
- navigating away mid-critical transition without safe handling

**Deliverable:** No duplicate pull race condition.

## 9.5 Final UX polish
- loading spinners
- micro-interactions
- improved spacing
- icon consistency
- proper typography hierarchy

**Deliverable:** Demo-ready presentation quality.

---

## 4. Suggested Build Order for CODEX

Ask CODEX to implement in this order exactly:

1. Project structure + dependencies + router
2. Domain models + local fallback JSON
3. Banner repository + home/banner UI from fallback JSON
4. Pull simulation engine + tests
5. Simulator page + pity input + results
6. Cache layer + source adapter interface
7. Community live source parser + fallback chain
8. Risk evaluator + Monte Carlo engine + evaluator page
9. Luck test page
10. Animation profile system + local video playback
11. Settings/debug tools
12. Final polish and cleanup

Do **not** ask CODEX to build everything in one pass.

---

## 5. Definition of Done

The project is considered MVP-complete when all the following are true:

- App launches on iOS simulator
- Current banner list displays from live source, cache, or fallback
- User can select a banner and simulate single/ten pulls
- Pity and guarantee state update correctly
- User can evaluate success probability from current resources
- Luck test mode works
- Summon flow includes rarity-based animation playback
- App remains usable offline with cached/fallback banner data
- Core logic has unit tests
- No backend or login dependency exists

---

## 6. Recommended First Prompt for CODEX

Use this as the first implementation instruction:

> Build Phase 1 and Phase 2 only. Initialize a Flutter iOS-first app with Riverpod and go_router. Create the folder structure, app shell, theme, normalized banner models with freezed/json_serializable, a local fallback banner JSON asset, a local fallback banner source, a banner repository, a home page showing current version + current banners, and a banner detail page. Do not implement live fetching, simulator logic, evaluator, or animations yet. Keep code modular and production-like.

---

## 7. Recommended Second Prompt for CODEX

> Build Phase 3 only. Implement pure-domain summon simulation logic for Wuthering Waves style banners. Add pity state, 4-star guarantee, 5-star hard pity, limited character 50/50 then next guaranteed featured behavior, and limited weapon guaranteed featured behavior. Add deterministic seeded debug mode and unit tests. Do not build animation or live fetch yet.

---

## 8. Recommended Third Prompt for CODEX

> Build Phase 4 only. Create the simulator page wired to the simulation engine. Add pity input, guarantee toggle, single pull, ten pull, result display, session history, and reset flow. Use placeholder visuals only. Do not add live source fetching or evaluator yet.
