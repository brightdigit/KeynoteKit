# KeynoteKit

A Swift package that **authors** Keynote `.key` files — slide transitions and
object builds — by writing the format directly. No Python, `keynote-parser`,
`mise`, or AppleScript at runtime.

```swift
import KeynoteKit

struct TitleSlide: SlideContent {
  var body: some SlideContent {
    Slide {
      TextBox("Title")
        .magicId("title")
        .position(x: 200, y: 200)
        .frame(width: 800, height: 120)
        .fontSize(72)
        .build(.in) {
          Dissolve()
            .duration(1)
            .trigger(.onClick)
        }
    }
    .transition(.magicMove.duration(1))
  }
}

struct MyTalk: Presentation {
  var body: some SlideContent {
    TitleSlide()
  }

  var buildCount: Int { 1 }  // one `.build(...)` above
}

try MyTalk().write(to: url)  // basedOn: defaults to the bundled template
```

A `Presentation` is the root of the content hierarchy, like SwiftUI's `App`:
its `body` is the slide order, and conforming gives you `deck` and
`write(to:basedOn:)`. Without it, wrap content in a `Deck` yourself:

```swift
let deck = Deck {
  TitleSlide()
}
try deck.write(to: url)
```

`TextBox` is the drawable; `Text` is a styled span inside one. Each bare
`Text` in a `TextBox` builder is its own paragraph, and multi-span lines use
`Paragraph`:

```swift
TextBox {
  Paragraph {
    Text("Bold").bold()
    Text(" and plain")
  }
  Text("A second paragraph").italic()
}
```

Magic Move is declared on the **outgoing** slide of a pair; drawables that
share a `magicId` across the pair must have the same type and content.

### One file per slide

Slides are plain `SlideContent` types, so a real deck keeps one slide per
file and lists them in order in its `Presentation`. The showcase deck in
[`Sources/KeynoteKitDemo`](Sources/KeynoteKitDemo/README.md) is laid out
this way:

```
Sources/KeynoteKitDemo/
  DemoDeck.swift        Presentation: body is the slide order
  Slides/TitleSlide.swift
  Slides/StylesSlide.swift
  Slides/ImageSlide.swift
  Support/DemoStyle.swift
```

```swift
public struct DemoDeck: Presentation {
  public var body: some SlideContent {
    TitleSlide()
    StylesSlide()
    ImageSlide()
  }

  public init() {}
}
```

Layout uses SwiftUI-style stacks. A stack child fills the cross axis by
default, so most slides only name heights:

```swift
struct StylesSlide: SlideContent {
  var body: some SlideContent {
    Slide {
      VStack(spacing: 20) {
        TextBox("Supports a variety of styles")
          .frame(height: 180)
          .fontSize(72)
        Spacer()
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .padding(80)
    }
  }
}
```

Write the showcase deck with `swift run KeynoteKitDemoTool`, or ⌘R on the
`KeynoteKitDemoTool` scheme in Xcode. It writes `keynotekit-demo/demo.key` at
the package root (or into a directory you pass), prints that path, and opens a
*copy* in Keynote, because Keynote autosaves in place. Pass `--no-open` to skip
opening.

**Status:** research is done, and the Swift package is in progress on the
integration branch **`v0.1.x`**. The container stack (Snappy, `IWAFraming`,
the vendored Keynote 15.3 protobuf schema, the bundled template) and the
authoring DSL (transitions, builds, Magic Move, text formatting, images,
stacks) are in place. See [`.claude/PLAN.md`](.claude/PLAN.md) for the
v0.1.0 goal and decision log, and `gh issue list --milestone v0.1.0` for the
remaining work.

## Requirements

- **Swift 6.4 and newer only** (`// swift-tools-version: 6.4`)
- macOS 14+, iOS 17+, tvOS 17+, watchOS 10+, visionOS 1+
- Preferred build:
  `DEVELOPER_DIR=/Applications/Xcode-beta.app/Contents/Developer xcrun swift build`
- Secondary: `swiftly run swift build +6.4.x-snapshot-2026-06-15`

## Layout

```
.claude/PLAN.md         v0.1.0 goal, steps, decision log
Package.swift
Sources/                Swift products (Snappy, IWAFraming, KeynoteKit, …)
                        KeynoteKitDemo: the showcase deck, one file per slide
research/               completed reverse-engineering (format spec + Python reference)
  findings/             format notes — treat as established
  tools/                Python reference backend (goldens / diagnostics only)
  fixtures/             24 human-authored .key files (test corpus)
  vendor/               Keynote 15.3 protos + 14.4 registry
```

## Research (completed)

The `research/` tree is the finished reverse-engineering phase (squash-merged
as PR #1 / `ab23b45`). It used differential diffing of minimal Keynote pairs to
learn how transitions and builds are represented. Resume notes:
[`research/findings/HANDOFF.md`](research/findings/HANDOFF.md).

Python tooling under `research/` is a **reference backend** for regenerating
golden decks and diagnostics — never a runtime dependency of the Swift package.

To exercise the research harness (needs Keynote + mise):

```
mise trust
mise exec -- python3 -m ensurepip --upgrade
mise exec -- python3 -m pip install 'keynote-parser==1.14.4.0' 'grpcio-tools==1.82.1'
mise run test                     # => DECKKIT TEST PASS
mise run prepare-keynote-parser
mise run verify-pack
```

## Deferred

Past v0.1.0 work is filed as issues
[#2](https://github.com/brightdigit/KeynoteKit/issues/2)–[#10](https://github.com/brightdigit/KeynoteKit/issues/10)
(from-scratch synthesis, geometry, shapes/images, public reading API, CI runner,
ScriptingBridge escape hatch, etc.).
