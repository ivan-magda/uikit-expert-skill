# UIKit Expert Skill

An AI agent skill for writing correct, performant, modern UIKit code in Swift.

<img src="demo.gif" alt="Installing the uikit-expert skill" width="600">

## Table of Contents

- [Background](#background)
- [Philosophy](#philosophy)
- [Features](#features)
- [Installation](#installation)
- [Usage](#usage)
- [Troubleshooting](#troubleshooting)
- [Support](#support)
- [Project Structure](#project-structure)
- [Contributing](#contributing)
- [License](#license)

## Background

AI coding assistants tend to produce UIKit code with the same recurring mistakes: geometry work in `viewDidLoad` instead of `viewIsAppearing`, missing `[weak self]` in escaping closures, deprecated `cell.textLabel` instead of `UIContentConfiguration`, and navigation bar appearance set on the wrong object. This skill gives an agent the facts it needs to catch and fix those mistakes.

It ships in the Agent Skills format, so it works with any assistant that reads `SKILL.md` or `AGENTS.md`, including Claude Code, Cursor, Windsurf, and Codex. The entry point, `SKILL.md`, routes the agent through one of three workflows (review, improve, or implement) and points it at the matching reference file for the task at hand.

## Philosophy

The skill teaches facts and best practices, not architecture. It draws a hard line:

- It uses "always" or "never" only for correctness, like setting `translatesAutoresizingMaskIntoConstraints = false` on programmatic views.
- It uses "consider" or "suggest" for optimizations, like image downsampling or list prefetching.
- It enforces no architecture. No MVVM, VIPER, or Coordinator mandate.
- It dictates no formatting. No property ordering, file structure, or naming rules.
- It optimizes for correctness first, then performance, following Apple's documented APIs and Human Interface Guidelines.

## Features

Fourteen reference files cover the surface area an agent hits when working with UIKit:

| Domain | Key topics |
| --- | --- |
| Lifecycle | `viewIsAppearing` (iOS 13+), child VC containment, deallocation verification |
| Auto Layout | Batch activation, zero-churn constraints, constraint animation, `.flushUpdates` (iOS 26) |
| Collection views | Diffable data sources, stable identity, compositional layout, list configuration |
| Cell configuration | `UIContentConfiguration`, `UIBackgroundConfiguration`, `configurationUpdateHandler` |
| List performance | Prefetching with Swift concurrency, cell reuse race condition, `reconfigureItems` |
| Navigation | Four-slot `UINavigationBarAppearance`, concurrent transition guards, Liquid Glass |
| Animation | API selection, `UIViewPropertyAnimator` state machine, spring animations |
| Memory | Retain cycle traps (Timer, NotificationCenter, CADisplayLink, nested closures), Task retention |
| Concurrency | `@MainActor`, Task lifecycle, Swift 6 migration, `Task.detached` pitfalls |
| Interop | `UIHostingController` containment, `sizingOptions`, `UIViewRepresentable` lifecycle |
| Images | ImageIO downsampling, decoded bitmap math, cancel/clear/verify pattern |
| Keyboard | `UIKeyboardLayoutGuide`, iPad floating keyboard, scroll view sync |
| Adaptive | `registerForTraitChanges`, Dynamic Type, CGColor dark mode trap, VoiceOver |
| Modern APIs | Observation framework, `updateProperties()`, `.flushUpdates`, mandatory UIScene |

Each reference is self-contained, with correct and incorrect Swift examples, a "why" for every recommendation, and a checklist at the bottom.

The guidance spans iOS 13 through 27:

- **iOS 13+**: `viewIsAppearing` (back-deployed), `UINavigationBarAppearance`
- **iOS 14+**: `UIContentConfiguration`, `CellRegistration`, compositional layout list configuration
- **iOS 15+**: `UIKeyboardLayoutGuide`, `reconfigureItems`, `scrollEdgeAppearance` changes
- **iOS 17+**: `registerForTraitChanges`, custom traits, spring animation API
- **iOS 18+**: `UIObservationTrackingEnabled` (opt-in), automatic trait tracking
- **iOS 26+**: `updateProperties()`, `.flushUpdates`, Liquid Glass, `UIScreen.main` deprecated
- **iOS 27+**: UIScene required for apps built with the iOS 27 SDK, resizable iPhone apps, `navigationBarMinimization`, iPhone sidebar, section provider observation tracking

## Installation

Pick the path that matches your assistant.

### skills.sh (recommended)

```bash
npx skills add https://github.com/ivan-magda/uikit-expert-skill --skill uikit-expert
```

See the [skills.sh platform page](https://skills.sh/ivan-magda/uikit-expert-skill/uikit-expert) for details.

### Claude Code plugin

Add the marketplace, then install the skill:

```bash
/plugin marketplace add ivan-magda/uikit-expert-skill
/plugin install uikit-expert@uikit-expert-skill
```

To enable the skill for everyone on a repository, add this to the project's `.claude/settings.json`:

```json
{
  "enabledPlugins": {
    "uikit-expert@uikit-expert-skill": true
  },
  "extraKnownMarketplaces": {
    "uikit-expert-skill": {
      "source": {
        "source": "github",
        "repo": "ivan-magda/uikit-expert-skill"
      }
    }
  }
}
```

Claude Code prompts each team member to install the skill when they open the project.

### Manual install

1. Clone this repository.
2. Install or symlink the [`plugin/skills/uikit-expert/`](plugin/skills/uikit-expert/) folder following your tool's official skills docs:
   - [Codex: where to save skills](https://developers.openai.com/codex/skills/#where-to-save-skills)
   - [Claude: using skills](https://platform.claude.com/docs/en/agents-and-tools/agent-skills/overview#using-skills)
   - [Cursor: enabling skills](https://cursor.com/docs/context/skills#enabling-skills)

If you linked `uikit-expert/` before 1.4.1, updating your clone to 1.4.3 restores that link. The old path now points to `plugin/skills/uikit-expert/`. If your checkout does not support symlinks, use the latter path directly.

## Usage

Once the skill is installed, ask your agent to use it for any UIKit task. For example:

> Use the uikit-expert skill to review the current UIKit code for lifecycle, memory management, and performance issues.

> Use uikit-expert to fix a collection view cell that shows the previous image after reuse.

> Use uikit-expert to build a UIKit form that keeps the active text field above a floating keyboard.

The agent reads `SKILL.md`, picks the matching workflow, and pulls in the relevant reference file. To confirm it loaded, check that the agent cites the workflow and checklists from `SKILL.md` and jumps into a specific reference file for your task.

## Troubleshooting

If `npx skills update -g` reports `No matching skills found` for an installation from 1.4.0, reinstall once with the same agents selected. This updates the saved path to `plugin/skills/uikit-expert/SKILL.md`.

```sh
npx skills add https://github.com/ivan-magda/uikit-expert-skill --skill uikit-expert -g
```

For a manual install, check that the folder contains both `SKILL.md` and `references/`. Run `npx skills list` in your project or `npx skills list -g` for global installs. In Claude Code, check `claude plugin details uikit-expert@uikit-expert-skill`. Refresh the marketplace and update the plugin if you see an older version.

## Support

[Open a GitHub issue](https://github.com/ivan-magda/uikit-expert-skill/issues) with the install method, tool version and a minimal example. Remove private data from any code or logs.

## Project Structure

```
uikit-expert-skill/
├── .claude-plugin/marketplace.json
├── AGENTS.md
├── packaging/tessl-plugin.json
├── uikit-expert -> plugin/skills/uikit-expert
└── plugin/
    ├── README.md                     # Directory overview and examples
    ├── .claude-plugin/               # Claude plugin manifest
    └── skills/uikit-expert/
        ├── SKILL.md                 # Workflow router
        └── references/
            ├── view-controller-lifecycle.md
            ├── auto-layout.md
            ├── modern-collection-views.md
            ├── cell-configuration.md
            ├── list-performance.md
            ├── navigation-patterns.md
            ├── animation-patterns.md
            ├── memory-management.md
            ├── concurrency-main-thread.md
            ├── uikit-swiftui-interop.md
            ├── image-loading.md
            ├── keyboard-scroll.md
            ├── adaptive-appearance.md
            └── modern-uikit-apis.md
```

## Contributing

Issues and pull requests are welcome. When adding content, keep it UIKit-specific and factual: reserve "always" and "never" for correctness, and present optimizations as suggestions. The authoring rules live in [AGENTS.md](AGENTS.md).

## License

Released under the [MIT License](LICENSE).
