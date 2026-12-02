//
//  KeynoteKitDemoToolCommand.swift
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
import IWAFraming
import KeynoteKit
import KeynoteKitDemo

#if canImport(AppKit)
  import AppKit
#endif

/// Writes the #56 showcase deck and opens a copy of it in Keynote:
/// `swift run KeynoteKitDemoTool [output-directory] [--no-open]`.
///
/// The output directory defaults to `keynotekit-demo/` at the package root,
/// found from this file's path, so `swift run` and Xcode's Run (which
/// starts in DerivedData) write to the same place.
///
/// Authored through the public DSL (`DemoDeck`, a `Presentation`) from the
/// bundled template, then structurally self-checked: every record must
/// decode and the UUID-map invariants must hold. A structural pass does not
/// imply Keynote will open or render the file — that remains a human gate
/// (`docs/RELEASING.md`).
///
/// Keynote autosaves in place, so the tool never opens the pristine write:
/// it copies the deck to a temporary directory and opens the copy. Both
/// paths are always printed. `--no-open` skips the copy and the open.
///
/// The entry point lives here rather than in the library: output path,
/// verification, and opening Keynote are this tool's policy, not something
/// `Presentation` should decide for every consumer.
@main
internal enum KeynoteKitDemoToolCommand {
  /// Writes `demo.key`, self-checks, prints its path, and opens a copy.
  internal static func main() throws {
    let options = DemoToolOptions(arguments: Array(CommandLine.arguments.dropFirst()))
    try FileManager.default.createDirectory(
      at: options.directory,
      withIntermediateDirectories: true
    )
    let url = options.directory.appending(path: "demo.key")
    let presentation = DemoDeck()
    try presentation.write(to: url)
    try verify(url: url, buildCount: presentation.buildCount)
    print("wrote \(url.path)")
    print("Structural self-check passed (#56). The tutorial body is still to be authored.")

    guard options.open else {
      print("Skipped opening (--no-open). Open a *copy*: Keynote autosaves in place.")
      return
    }
    let copy = try reviewCopy(of: url)
    print("copy  \(copy.path)")
    openInKeynote(copy)
  }

  /// Copies `url` to a fresh timestamped file in the temporary directory, so
  /// Keynote's autosave can never touch the pristine write.
  private static func reviewCopy(of url: URL) throws -> URL {
    let directory = FileManager.default.temporaryDirectory
      .appending(path: "KeynoteKitDemoTool", directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    let stamp = Int(Date().timeIntervalSince1970)
    let copy = directory.appending(path: "demo-\(stamp).key")
    try FileManager.default.copyItem(at: url, to: copy)
    return copy
  }

  /// Opens `url` in its default app. Uses `NSWorkspace`, never `Process`,
  /// so the target still compiles on platforms without either.
  private static func openInKeynote(_ url: URL) {
    #if canImport(AppKit)
      if NSWorkspace.shared.open(url) {
        print("opened the copy in Keynote")
      } else {
        print("Couldn't open the copy; open it by hand: \(url.path)")
      }
    #else
      print("Opening Keynote needs macOS; open the copy by hand.")
    #endif
  }

  /// Reopens a written deck and applies the structural gates: every record
  /// decodes; the UUID-map invariants hold for the expected build count.
  private static func verify(url: URL, buildCount: Int) throws {
    let bundle = try KeyBundle(contentsOfZip: Array(try Data(contentsOf: url)))
    let surgeon = try KeynoteArchiveSurgeon(bundle: bundle)
    for member in surgeon.members {
      for record in member.records {
        _ = try record.decodedMessages()
      }
    }
    try UUIDMapVerifier.verify(members: surgeon.members, expectedBuildCount: buildCount)
  }
}
