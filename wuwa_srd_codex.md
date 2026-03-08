# SRD — Wuthering Waves Convene Simulator & Luck Evaluation App
Version: 1.0  
Platform: Flutter iOS App (iPhone first)  
Project Type: coursework / prototype / local-first app  
Language: Traditional Chinese UI, code comments in English  
Target User: Wuthering Waves players who want to simulate pulls and estimate risk before spending actual pulls

---

## 1. Product Summary

Build a Flutter iOS app themed around **Wuthering Waves** that allows users to:

1. Automatically fetch the **current live convene banners** for the current game version.
2. Simulate single pulls and ten-pulls using banner-specific pity rules.
3. Evaluate whether their current resources are enough to hit a target outcome.
4. View a "luck forecast" / probability analysis before actually pulling in-game.
5. Show a **high-fidelity summon presentation** inspired by the game using local media playback (video / GIF / Lottie-based layered animation).

This app is **not** an account tool, login tool, or game data sync tool.  
This app is a **local simulator and planner**.

---

## 2. Product Goals

### 2.1 Primary Goals
- Give the user a satisfying summon simulation experience.
- Make the app useful before real pulls, not just a toy.
- Auto-update banner data so the app stays relevant across game versions.
- Keep the implementation simple enough for a vibe-coding workflow.

### 2.2 Non-Goals
- No user accounts
- No cloud sync
- No social features
- No real-money functions
- No in-game data scraping from user account
- No jailbreaking / packet sniffing / reverse engineering requirements

---

## 3. Current Live Data Assumption (Seed Requirement)

The app must be designed to fetch live banner data dynamically.  
However, for development and testing, seed the app with a fallback snapshot.

### 3.1 Seed Snapshot (for dev fallback only)
As of 2026-03-08, current public banner trackers indicate:
- Game version: **3.1 Phase 2**
- Character banners: **Luuk Herssen**, **Galbrena**
- Weapon banners: **Daybreaker's Spine**, **Lux & Umbra**
- Banner period: **2026-02-26 to 2026-03-18**

### 3.2 Banner Rule Assumptions
Use the following pull rules as configurable defaults:
- Limited character 5★ base rate: **0.8%**
- Limited character hard pity: **80**
- Limited character has **50/50** on featured 5★
- If user loses the limited character 50/50, the next 5★ is guaranteed featured
- Limited weapon 5★ base rate: **0.8%**
- Limited weapon hard pity: **80**
- Limited weapon featured 5★ is **guaranteed** when 5★ is hit
- At least one 4★ or higher every **10 pulls**

All rates and pity behavior must be implemented via a configurable rules model, not hardcoded in UI.

---

## 4. Core User Stories

### 4.1 Live Banner Discovery
As a player, I want the app to automatically show the current Wuthering Waves banners, so I do not need to manually update the app each version.

### 4.2 Pull Simulation
As a player, I want to simulate single pulls and ten-pulls on the current banner, so I can preview possible outcomes.

### 4.3 Pity Tracking
As a player, I want to set my current pity and guarantee state, so the simulator reflects my real in-game situation.

### 4.4 Risk Evaluation
As a player, I want to input my current pull resources and target (e.g. 1 copy, signature weapon), so I can estimate success chance before spending resources.

### 4.5 Luck Forecast
As a player, I want the app to give me a playful "luck reading" based on repeated simulations, so the app feels fun and thematic.

---

## 5. Functional Scope

### 5.1 Included in MVP
- Banner list auto-fetch
- Banner detail page
- Character pool simulation
- Weapon pool simulation
- Single pull / ten pull
- Current pity input
- Guarantee state input
- Pull history in current session
- Resource/risk calculator
- Probability simulation (Monte Carlo)
- Local summon animation playback
- Local cache for latest fetched banner data
- Fallback to bundled JSON when fetch fails

### 5.2 Excluded from MVP
- Real account sync
- Apple login / Google login
- Real payment conversion
- Multi-banner history archive UI beyond latest/current needs
- User profile / collection system
- Cloud save

---

## 6. Data Source Requirements

### 6.1 Source Strategy
Implement a **source adapter architecture** for banner ingestion.

Priority order:
1. **Official Wuthering Waves news / event / banner announcements** if machine-readable HTML is available.
2. Official social announcement sources if the website structure is insufficient.
3. A structured community fallback parser for banner pages.
4. Local bundled JSON fallback.

Reason:  
Official site searchability and page structure may be inconsistent, while community trackers are often easier to parse. The app should therefore support multiple adapters and degrade gracefully.

### 6.2 Required Normalized Banner Schema
Define a normalized model:

```ts
BannerFeed {
  source: string
  fetchedAt: datetime
  versionLabel: string          // e.g. "3.1 Phase 2"
  banners: Banner[]
}

Banner {
  bannerId: string
  bannerType: "limited_character" | "limited_weapon" | "standard_character" | "standard_weapon" | "novice"
  name: string
  startAt: datetime
  endAt: datetime
  featuredFiveStars: FeaturedItem[]
  featuredFourStars: FeaturedItem[]
  pityRules: PityRules
  media: BannerMedia
}

FeaturedItem {
  id: string
  name: string
  rarity: 4 | 5
  itemType: "character" | "weapon"
  weaponClass?: string
  element?: string
  imageUrl?: string
}

PityRules {
  hardPity5: number
  hardPity4: number
  baseRate5: number
  baseRate4: number
  featured5GuaranteeMode: "5050_then_guarantee" | "always_featured" | "targeted" | "none"
  featured4GuaranteeMode: "featured_on_next_miss" | "none"
  pitySharedGroup: string
}

BannerMedia {
  cardImageUrl?: string
  splashImageUrl?: string
  localAnimationProfileId?: string
}
```

### 6.3 Refresh Behavior
- On app launch, fetch current banner feed.
- If fetch succeeds, cache locally.
- If fetch fails, use last successful cache.
- If no cache exists, use bundled fallback JSON.
- Show last updated timestamp in UI.

### 6.4 Manual Refresh
Provide a "Refresh Banner Data" action in settings/debug menu.

---

## 7. Pull Simulation Rules

### 7.1 General Requirements
Simulation must be deterministic by seed in debug mode and random in production mode.

### 7.2 Character Banner Rules
- Respect current pity count.
- Respect guarantee state after losing previous 50/50.
- On 5★ hit:
  - 50% chance featured if guarantee is false
  - 100% chance featured if guarantee is true
- On non-featured 5★ result:
  - set next featured guarantee = true

### 7.3 Weapon Banner Rules
- Respect current pity count.
- On 5★ hit:
  - featured weapon is guaranteed for limited weapon banner
- 4★ guarantee every 10 pulls
- 5★ pity shared within same limited weapon banner group per normalized rules config

### 7.4 Session State Model
```ts
SessionBannerState {
  bannerId: string
  pity5: number
  pity4: number
  guaranteedFeatured5: boolean
  guaranteedFeatured4: boolean
  totalPulls: number
  history: PullResult[]
}
```

### 7.5 Pull Result Model
```ts
PullResult {
  pullIndex: number
  rarity: 3 | 4 | 5
  itemName: string
  itemType: "character" | "weapon"
  wasFeatured: boolean
  wasGuaranteed: boolean
  pityBefore: number
  pityAfter: number
  timestamp: datetime
}
```

---

## 8. Risk Evaluation / Planner

### 8.1 Inputs
User can set:
- current astrite count
- current tide count by type
- current pity
- current featured guarantee state
- selected banner
- goal:
  - get 1 copy of featured character
  - get N copies of featured character
  - get signature weapon
  - get character + weapon combo

### 8.2 Outputs
The app must calculate:
- number of pulls available
- success probability
- average pulls needed
- median pulls needed
- p90 pulls needed
- worst sampled result
- best sampled result

### 8.3 Simulation Engine
Use Monte Carlo simulation with configurable trial count:
- quick mode: 1,000 trials
- normal mode: 10,000 trials
- debug mode: configurable

### 8.4 Recommendation Text
Generate local rule-based summary:
- "Safe to pull"
- "Reasonable risk"
- "High risk"
- "Do not expect guaranteed success"

Recommendation is derived from success probability thresholds:
- >= 85% => Safe to pull
- 60%–84% => Reasonable risk
- 35%–59% => Risky
- < 35% => Very risky

Thresholds should be constants and easy to tune.

---

## 9. Luck Test Mode

### 9.1 Purpose
Provide a playful feature that makes the app feel more fun and shareable.

### 9.2 Flow
- User taps "Test Today’s Luck"
- App runs repeated simulations on selected live banner
- App assigns a luck grade:
  - SSS / S / A / B / C / D
- App shows a thematic verdict:
  - "歐到離譜"
  - "今天還算能抽"
  - "建議觀望"
  - "你今天先冷靜"

### 9.3 Important Constraint
This feature must be explicitly framed as entertainment, not a real predictor.

---

## 10. Animation / Summon Presentation Requirements

### 10.1 Goal
Make the summon experience feel close to the game mood while staying realistic for a Flutter coursework project.

### 10.2 Acceptable Implementation Strategy
Prefer the following order:
1. **Short local MP4/WebM clips** for rarity reveal transitions
2. **Lottie** overlays for particles / streaks / glow
3. **GIF fallback** only if simpler assets are available

Reason:  
GIF is easy but inefficient and visually limiting. For Flutter on iOS, short local video playback generally performs better and looks closer to game presentation than large GIFs.

### 10.3 Required Animation States
At minimum:
- pull start transition
- 3★ result reveal
- 4★ result reveal
- 5★ result reveal
- ten-pull result grid reveal

### 10.4 Animation Profile System
Animation should be configurable by rarity:

```ts
AnimationProfile {
  id: string
  trigger: "single_pull" | "ten_pull" | "reveal_3" | "reveal_4" | "reveal_5"
  assetType: "video" | "gif" | "lottie"
  assetPath: string
  durationMs: number
  skippable: boolean
}
```

### 10.5 UX Rules
- User can skip animations
- "Fast mode" must exist
- Low-end fallback mode disables heavy animations
- Ten-pull must feel fast enough to repeat without frustration

### 10.6 Asset Constraint
Do not assume official game cinematic/video assets can be redistributed. Implement the app so it can use:
- developer-provided local placeholder assets
- custom imitation effects
- user-supplied media in a future debug-only path

The initial deliverable should ship with **original placeholder assets** or legally safe mock assets.

---

## 11. UI / Navigation Requirements

### 11.1 Main Pages
1. Home
2. Current Banner List
3. Banner Detail
4. Pull Simulator
5. Risk Evaluator
6. Luck Test
7. Session History
8. Settings / Debug

### 11.2 Home Page
Must show:
- app title
- current version label
- current live banners
- entry points:
  - simulate now
  - evaluate risk
  - luck test

### 11.3 Banner Detail Page
Must show:
- banner name
- time window
- featured 5★ list
- featured 4★ list
- banner type
- pity rule summary
- CTA: simulate

### 11.4 Pull Simulator Page
Must show:
- selected banner
- pity counters
- guarantee state
- single pull button
- ten pull button
- animation playback
- result cards
- session stats

### 11.5 Risk Evaluator Page
Must show:
- current resources input
- pity input
- guarantee input
- target selection
- run simulation button
- success rate
- recommendation summary
- stats cards

---

## 12. Non-Functional Requirements

### 12.1 Performance
- App cold start < 3 seconds on recent iPhone simulator
- Single pull action should feel responsive within 150 ms before animation begins
- Monte Carlo quick mode should complete within 2 seconds
- Normal mode should complete within 6 seconds

### 12.2 Reliability
- App must still work when offline using cached or bundled banner data
- Simulation must not crash if live fetch fails

### 12.3 Maintainability
- Rules data must be externalized to JSON/model config
- Source adapters must be swappable
- Animation assets must be isolated from pull logic

### 12.4 Observability
Provide debug logging for:
- banner feed fetch success/failure
- parser output summary
- pity transitions
- simulation batch statistics

---

## 13. Technical Requirements

### 13.1 Stack
- Flutter
- Dart
- iOS-first layout
- State management: Riverpod
- Routing: go_router

### 13.2 Suggested Packages
```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod:
  go_router:
  dio:
  freezed_annotation:
  json_annotation:
  intl:
  cached_network_image:
  video_player:
  lottie:
  shared_preferences:
  collection:
  fl_chart:
dev_dependencies:
  build_runner:
  freezed:
  json_serializable:
```

### 13.3 Local Persistence
Use local storage for:
- last fetched banner feed
- current session pity state
- settings
- luck test history (optional)

No database server required.

---

## 14. Architecture Requirements

### 14.1 Feature Modules
```text
lib/
  app/
  core/
    networking/
    storage/
    utils/
    constants/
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

### 14.2 Separation Rules
- Banner fetching/parsing logic must not live in UI widgets.
- Pull simulation logic must be pure-domain and testable.
- Animation orchestration must be separate from probability logic.

---

## 15. Source Adapter Requirements

Implement the following interfaces:

```ts
abstract class BannerFeedSource {
  Future<BannerFeed> fetchCurrentFeed();
}

class OfficialNewsSource implements BannerFeedSource {}
class OfficialSocialSource implements BannerFeedSource {}
class CommunityTrackerSource implements BannerFeedSource {}
class LocalFallbackSource implements BannerFeedSource {}
```

### 15.1 Source Resolution Strategy
- Try OfficialNewsSource
- If parse fails, try OfficialSocialSource
- If parse fails, try CommunityTrackerSource
- If parse fails, return LocalFallbackSource

### 15.2 Parsing Requirement
Parsers must normalize:
- version label
- phase label
- start/end dates
- featured 5★ names
- featured 4★ names
- weapon names
- banner type

---

## 16. Acceptance Criteria

### 16.1 Live Banner Data
- On fresh launch with internet, app fetches current banner feed and displays current version + current banners.
- If source A fails, fallback source chain still provides usable banner data.
- If offline, cached or bundled data is displayed with stale indicator.

### 16.2 Pull Simulation
- User can perform single pull and ten-pull on current live banner.
- Pity count updates correctly.
- Character banner 50/50 and next guarantee behavior work correctly.
- Weapon banner featured guarantee behavior works correctly.

### 16.3 Risk Evaluator
- User can input resources and pity state.
- App returns success probability and expected pull statistics.
- Results are consistent across repeated Monte Carlo runs within normal variance.

### 16.4 Animation
- Pull action triggers rarity-specific animation.
- User can skip animation.
- Fast mode reduces delay and still shows result clearly.

---

## 17. Edge Cases

- No internet on first launch
- Fetched source returns malformed HTML
- Banner dates missing or partial
- Community source names differ from official naming
- User sets pity outside valid range
- User asks for target impossible within selected resources
- User performs fast repeated pulls during animation
- User changes banner mid-session

---

## 18. Testing Requirements

### 18.1 Unit Tests
- pity transition logic
- 50/50 behavior
- weapon guarantee behavior
- ten-pull aggregation
- Monte Carlo simulation summary outputs

### 18.2 Integration Tests
- fetch + parse + normalize banner feed
- cached fallback path
- simulator page state update flow

### 18.3 Manual QA
- visual correctness of animation playback
- session reset behavior
- fast mode behavior
- offline banner display
- stale data badge behavior

---

## 19. Deliverables

### 19.1 Required
- Flutter iOS app source code
- local fallback banner JSON
- source adapter implementation
- summon simulation engine
- evaluation engine
- local media assets for reveal animation
- README with run instructions

### 19.2 Nice-to-Have
- chart of pull distribution
- export result screenshot
- theme toggle
- seeded debug mode

---

## 20. Implementation Priorities

### Phase 1
- project bootstrap
- models
- local fallback JSON
- simulator engine

### Phase 2
- current banner list UI
- pull UI
- pity state UI

### Phase 3
- live fetch source adapters
- cache
- stale indicator

### Phase 4
- risk evaluator
- Monte Carlo summary

### Phase 5
- summon animation
- fast mode
- polish

---

## 21. Final Constraints for CODEX

- Do not build backend services.
- Do not build account login.
- Keep all state local-first.
- Implement source adapters with graceful fallback.
- Treat live banner ingestion as best-effort with cache.
- Keep rules configurable and not hardcoded into widgets.
- Use placeholder-safe animation assets if official assets are unavailable.
- Optimize for demo quality and implementation reliability over feature sprawl.
