//
//  StreamTitleSlide.swift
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

/// Opens the "Result Builder Insanity" live stream.
///
/// The title is two explicit paragraphs rather than one wrapped line:
/// placeholder text lays out at the master body width whatever the frame
/// says (#52), so naming the break keeps it where the slide expects it.
internal struct StreamTitleSlide: SlideContent {
  internal var body: some SlideContent {
    Slide {
      VStack(spacing: 40) {
        Spacer()
        TextBox {
          Text("Result Builder")
          Text("Insanity")
        }
        .frame(height: 200)
        .fontSize(DemoStyle.titleSize)
        .bold()
        TextBox("Live stream, Wed Dec 2, 2026")
          .frame(height: 80)
          .fontSize(DemoStyle.subtitleSize)
        Spacer()
      }
      .frame(maxWidth: .infinity, maxHeight: .infinity)
      .padding(DemoStyle.margin)
    }
  }

  /// Creates the slide.
  internal init() {}
}
