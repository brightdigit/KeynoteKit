//
//  RealBuildersSlide.swift
//  KeynoteKit
//
//  Created by Leo Dion.
//  Copyright © 2026 BrightDigit.
//
//  Permission is hereby granted, free of charge, to any person
//  obtaining a copy of this software and associated documentation
//  files (the "Software"), to deal in the Software without
//  restriction, including without limitation the rights to use,
//  copy, modify, merge, publish, distribute, sublicense, and/or
//  sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following
//  conditions:
//
//  The above copyright notice and this permission notice shall be
//  included in all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
//  EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
//  OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
//  NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
//  HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
//  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
//  OTHER DEALINGS IN THE SOFTWARE.
//

import KeynoteKit

/// Two result-builder DSLs from real packages, side by side: KeynoteKit's
/// five builders and FCPKit's one.
///
/// Each column fills half the row; only the `HStack`'s main axis needs an
/// explicit `maxWidth`.
internal struct RealBuildersSlide: SlideContent {
  internal var body: some SlideContent {
    Slide {
      VStack(spacing: 40) {
        TextBox("Two real ones")
          .frame(height: 80)
          .fontSize(DemoStyle.headingSize)
          .bold()
        HStack(spacing: 60) {
          column(
            "KeynoteKit",
            builders: TextBox {
              Text("SlideBuilder")
              Text("SlideItemsBuilder")
              Text("ParagraphsBuilder")
              Text("TextRunsBuilder")
              Text("BuildEffectsBuilder")
            }
          )
          column("FCPKit", builders: TextBox("DocumentBuilder"))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .padding(DemoStyle.margin)
    }
  }

  /// Creates the slide.
  internal init() {}

  /// A package name over its builder type names, set in the code font.
  private func column(_ name: String, builders: TextBox) -> VStack {
    VStack(spacing: 20) {
      TextBox(name)
        .frame(height: 60)
        .fontSize(DemoStyle.subtitleSize)
        .bold()
      builders
        .frame(height: 260)
        .font(DemoStyle.codeFont, size: DemoStyle.bodySize)
      Spacer()
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
  }
}
