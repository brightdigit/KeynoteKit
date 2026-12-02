//
//  DemoToolOptions.swift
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

import Foundation

/// The demo tool's command line: an optional output directory and `--no-open`.
internal struct DemoToolOptions {
  /// The package root: this file is `Sources/KeynoteKitDemoTool/<file>.swift`.
  private static var packageRoot: URL {
    URL(filePath: #filePath)
      .deletingLastPathComponent()
      .deletingLastPathComponent()
      .deletingLastPathComponent()
  }

  /// Where `demo.key` is written, always absolute.
  internal let directory: URL
  /// Whether to copy the deck and open the copy in Keynote.
  internal let open: Bool

  /// Parses the arguments after the executable name.
  internal init(arguments: [String]) {
    open = !arguments.contains("--no-open")
    if let path = arguments.first(where: { !$0.hasPrefix("--") }) {
      directory = URL(filePath: path, directoryHint: .isDirectory).absoluteURL
    } else {
      directory = Self.packageRoot.appending(path: "keynotekit-demo", directoryHint: .isDirectory)
    }
  }
}
