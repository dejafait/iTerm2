//
//  PreferencesSearchTests.swift
//  ModernTests
//
//  Ported from iTerm2XCTests/iTermPreferencesSearchTests.m. Covers document tokenization and
//  querying in iTermPreferencesSearchEngine.
//

import XCTest
import Cocoa
import BetterFontPicker
@testable import iTerm2SharedARC

final class PortraitSettingsLayoutTests: XCTestCase {
    func testControlsReflowWithoutLosingIdentityAndRestoreDesktopFrames() {
        let content = NSView(frame: NSRect(x: 0, y: 0, width: 1200, height: 200))
        let first = NSTextField(labelWithString: "First setting")
        first.frame = NSRect(x: 20, y: 140, width: 450, height: 24)
        let second = NSTextField(string: "Editable value")
        second.frame = NSRect(x: 650, y: 140, width: 450, height: 24)
        content.addSubview(first)
        content.addSubview(second)
        let original = second.frame
        let host = iTermPortraitSettingsHost(content: content)
        host.frame = NSRect(x: 0, y: 0, width: 760, height: 120)
        host.layoutSubtreeIfNeeded()
        host.layout()
        XCTAssertTrue(second.superview === content)
        XCTAssertLessThanOrEqual(second.frame.maxX, content.bounds.width)
        XCTAssertNotEqual(first.frame.minY, second.frame.minY)
        XCTAssertLessThanOrEqual(content.bounds.height - max(first.frame.maxY, second.frame.maxY), 20)
        XCTAssertEqual(second.stringValue, "Editable value")
        host.frame.size.height = 300
        host.layout()
        XCTAssertLessThanOrEqual(content.bounds.height - max(first.frame.maxY, second.frame.maxY), 20)
        host.frame.size.width = 1200
        host.layout()
        XCTAssertEqual(second.frame.minX, original.minX)
        XCTAssertEqual(second.frame.size, original.size)
        XCTAssertEqual(content.bounds.maxY - second.frame.maxY, 200 - original.maxY)
    }

    func testWideSettingsSheetReflowsAndRetainsItsControls() {
        let parent = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 800, height: 800), styleMask: [.titled], backing: .buffered, defer: true)
        let sheet = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 900, height: 400), styleMask: [.titled], backing: .buffered, defer: true)
        let field = NSTextField(string: "Sample rule")
        field.frame = NSRect(x: 600, y: 200, width: 280, height: 24)
        sheet.contentView?.addSubview(field)
        iTermPortraitSettingsCoordinator.adaptSheet(sheet, parent: parent)
        sheet.contentView?.layoutSubtreeIfNeeded()
        XCTAssertEqual(sheet.frame.width, 800)
        XCTAssertTrue(sheet.contentView is iTermPortraitSettingsHost)
        XCTAssertTrue(field.window === sheet)
        XCTAssertLessThanOrEqual(field.frame.maxX, field.superview!.bounds.width)
        XCTAssertEqual(field.stringValue, "Sample rule")
    }

    func testExistingProfileFormUsesOneScrollerAndRestoresDesktop() {
        let content = NSView(frame: NSRect(x: 0, y: 0, width: 1200, height: 300))
        let inner = NSScrollView(frame: content.bounds)
        inner.hasVerticalScroller = true
        let document = NSView(frame: NSRect(x: 0, y: 0, width: 1200, height: 500))
        let field = NSTextField(string: "Profile value")
        field.frame = NSRect(x: 650, y: 400, width: 450, height: 24)
        document.addSubview(field)
        inner.documentView = document
        content.addSubview(inner)
        let original = field.frame
        let host = iTermPortraitSettingsHost(content: content)
        host.frame = NSRect(x: 0, y: 0, width: 760, height: 40)
        host.layout()
        XCTAssertFalse(inner.hasVerticalScroller)
        XCTAssertLessThanOrEqual(field.frame.maxX, document.bounds.width)
        XCTAssertGreaterThan(content.frame.height, host.contentSize.height)
        XCTAssertEqual(field.stringValue, "Profile value")
        host.frame.size.width = 1200
        host.layout()
        XCTAssertTrue(inner.hasVerticalScroller)
        XCTAssertEqual(field.frame, original)
    }

    func testProfileListColumnsFitAfterHeightOnlyResize() {
        let list = ProfileListView(frame: NSRect(x: 0, y: 0, width: 300, height: 600))
        list.frame.size.height = 140
        func check(_ view: NSView) {
            if let split = view as? NSSplitView {
                for column in split.subviews {
                    XCTAssertGreaterThanOrEqual(column.frame.minY, 0)
                    XCTAssertLessThanOrEqual(column.frame.maxY, split.bounds.height)
                }
            }
            if !(view is NSScrollView) { view.subviews.forEach(check) }
        }
        check(list)
    }

    func testPortraitPanelGeometryAudit() throws {
        let previous = iTermAdvancedSettingsModel.portraitSettingsLayout()
        iTermAdvancedSettingsModel.setPortraitSettingsLayout(true)
        defer { iTermAdvancedSettingsModel.setPortraitSettingsLayout(previous) }
        let panel = PreferencePanel(profileModel: ProfileModel.sharedInstance(), editCurrentSessionMode: false)
        let window = try XCTUnwrap(panel.window)
        defer { window.close() }
        let root = try XCTUnwrap(panel.value(forKey: "_tabView") as? NSTabView)
        let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(".build/native-screenshots/settings-audit")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        var report: [String] = []
        var captureURLs: [URL] = []
        var visited: Set<String> = []
        for size in [NSSize(width: 800, height: 1000), NSSize(width: 1200, height: 800),
                     NSSize(width: 800, height: 600), NSSize(width: 640, height: 800)] {
            window.setFrame(NSRect(origin: .zero, size: size), display: false)
            func visit(_ view: NSView, _ path: String) throws {
                if let tabs = view as? NSTabView {
                    for (index, item) in tabs.tabViewItems.enumerated() {
                        tabs.selectTabViewItem(item)
                        if let controller = tabs.delegate as? iTermPreferencesBaseViewController {
                            let settled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
                                (controller.value(forKey: "_desiredFrame") as? NSValue)?.rectValue == .zero
                            }, object: nil)
                            wait(for: [settled], timeout: 10)
                        }
                        window.setFrame(NSRect(origin: .zero, size: size), display: false)
                        window.contentView?.layoutSubtreeIfNeeded()
                        if let content = item.view { try visit(content, path + "-" + String(index) + "-" + item.label) }
                    }
                    return
                }
                if let host = view as? iTermPortraitSettingsHost {
                    visited.insert(path)
                    host.layoutSubtreeIfNeeded()
                    host.layout()
                    XCTAssertTrue(host.documentView === host.originalView, path + " must retain its scroll document")
                    if path.hasSuffix("-AI-0-General"), size == NSSize(width: 800, height: 1000) {
                        XCTAssertGreaterThan(host.bounds.height, 700, "Nested pages must use the available portrait height")
                    }
                    if path.hasSuffix("-Workgroups"), size.width <= 800 {
                        XCTAssertLessThan(host.originalView.bounds.height, 800, "Keep the native Workgroups editor layout")
                    }
                    XCTAssertEqual(host.originalView.frame.origin, .zero, path)
                    report.append("PANEL " + path + " " + String(describing: size) + " host=" + String(describing: host.frame) + " doc=" + String(describing: host.originalView.frame) + " clip=" + String(describing: host.contentView.frame) + " visible=" + String(describing: host.documentVisibleRect) + " parent=" + String(describing: host.superview))
                    var controls = 0
                    func check(_ current: NSView) {
                        if current.isHidden { return }
                        if let picker = current as? FontPickerCompositeView {
                            for component in picker.subviews where !component.isHidden {
                                XCTAssertLessThanOrEqual(component.frame.maxX, picker.bounds.width + 1,
                                                         path + " font picker controls must not be clipped")
                            }
                        }
                        if let control = current as? NSControl {
                            controls += 1
                            let rect = control.convert(control.bounds, to: host.originalView)
                            report.append("  " + String(describing: type(of: control)) + " " + ((control as? NSButton)?.title ?? (control as? NSTextField)?.stringValue ?? "") + " " + String(describing: rect))
                            XCTAssertGreaterThanOrEqual(rect.minX, -1, path)
                            let rightEdge = max(host.originalView.bounds.maxX, host.documentVisibleRect.maxX)
                            XCTAssertLessThanOrEqual(rect.maxX, rightEdge + 1, path)
                            XCTAssertGreaterThanOrEqual(rect.minY, -1, path)
                            XCTAssertLessThanOrEqual(rect.maxY, host.originalView.bounds.maxY + 1, path)
                            return
                        }
                        if let scroll = current as? NSScrollView {
                            if !scroll.hasVerticalScroller, let document = scroll.documentView,
                               !(document is NSTableView), !(document is NSTextView), !(document is NSCollectionView) {
                                check(document)
                            }
                            return
                        }
                        if current is NSTabView { return }
                        current.subviews.forEach(check)
                    }
                    check(host.originalView)
                    if path.hasSuffix("-Bookmarks-2-Text"), size.width == 800 {
                        XCTAssertGreaterThan(controls, 10, "Audit the contents of upstream profile scroll views too")
                    }
                    if host.window === window {
                        let visible = host.documentVisibleRect
                        var upper: CGFloat = 0
                        func top(_ current: NSView) {
                            if current.isHidden { return }
                            if current is NSControl {
                                upper = max(upper, current.convert(current.bounds, to: host.originalView).maxY)
                                return
                            }
                            if let scroll = current as? NSScrollView {
                                if !scroll.hasVerticalScroller, let document = scroll.documentView,
                                   !(document is NSTableView), !(document is NSTextView), !(document is NSCollectionView) {
                                    top(document)
                                }
                                return
                            }
                            current.subviews.forEach(top)
                        }
                        top(host.originalView)
                        XCTAssertLessThanOrEqual(upper, visible.maxY + 1, path + " first row must be visible")
                        if path.hasSuffix("-Closing"), let content = window.contentView {
                            XCTAssertLessThan(visible.maxY - upper, 80, "Anchor desktop forms to the top")
                            let viewport = host.convert(host.bounds, to: content)
                            XCTAssertLessThan(content.bounds.maxY - viewport.maxY, 100, "Keep navigation near the top at every width")
                        }
                    }
                    if path.hasSuffix("-Bookmarks-2-Text"), size.width <= 800 {
                        let top = host.contentView.bounds.origin
                        let bottom = host.originalView.isFlipped
                            ? max(0, host.originalView.bounds.height - host.contentSize.height) : 0
                        host.contentView.scroll(to: NSPoint(x: 0, y: bottom))
                        host.reflectScrolledClipView(host.contentView)
                        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: host.bounds))
                        host.cacheDisplay(in: host.bounds, to: bitmap)
                        try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                            .write(to: directory.appendingPathComponent("profile-text-bottom-" + String(Int(size.width)) + ".png"))
                        host.contentView.scroll(to: top)
                        host.reflectScrolledClipView(host.contentView)
                    }
                    if path.hasSuffix("-Closing"), size == NSSize(width: 800, height: 1000) {
                        let rect = NSRect(x: 0, y: host.isFlipped ? 0 : max(0, host.bounds.height - 230),
                                          width: host.bounds.width, height: min(230, host.bounds.height))
                        let bitmap = try XCTUnwrap(host.bitmapImageRepForCachingDisplay(in: rect))
                        host.cacheDisplay(in: rect, to: bitmap)
                        try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                            .write(to: directory.appendingPathComponent("portrait-settings-closing-800.png"))
                    }
                    if let content = window.contentView, host.window === window {
                        let bitmap = try XCTUnwrap(content.bitmapImageRepForCachingDisplay(in: content.bounds))
                        content.cacheDisplay(in: content.bounds, to: bitmap)
                        try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
                            .write(to: directory.appendingPathComponent(String(Int(size.width)) + "x" + String(Int(size.height)) + path + ".png"))
                        captureURLs.append(directory.appendingPathComponent(String(Int(size.width)) + "x" + String(Int(size.height)) + path + ".png"))
                    }
                    return
                }
                for child in view.subviews { try visit(child, path) }
            }
            try visit(root, "settings")
        }
        XCTAssertGreaterThanOrEqual(visited.count, 38, "Cover all top-level categories and nested pages")
        // Contact sheets make the complete screen inventory reviewable.
        for start in stride(from: 0, to: captureURLs.count, by: 12) {
            let urls = Array(captureURLs[start..<min(start + 12, captureURLs.count)])
            let image = NSImage(size: NSSize(width: 1200, height: 1200))
            image.lockFocus()
            NSColor.white.setFill()
            NSRect(x: 0, y: 0, width: 1200, height: 1200).fill()
            for (index, url) in urls.enumerated() {
                let rect = NSRect(x: CGFloat(index % 4) * 300, y: CGFloat(2 - index / 4) * 400, width: 300, height: 380)
                NSImage(contentsOf: url)?.draw(in: rect)
                (url.deletingPathExtension().lastPathComponent as NSString).draw(at: NSPoint(x: rect.minX, y: rect.maxY), withAttributes: [.font: NSFont.systemFont(ofSize: 8), .foregroundColor: NSColor.black])
            }
            image.unlockFocus()
            let bitmap = try XCTUnwrap(NSBitmapImageRep(data: try XCTUnwrap(image.tiffRepresentation)))
            try XCTUnwrap(bitmap.representation(using: .png, properties: [:])).write(to: directory.appendingPathComponent("contact-" + String(start) + ".png"))
        }
        try report.joined(separator: "\n").write(to: directory.appendingPathComponent("geometry.txt"), atomically: true, encoding: .utf8)
    }

    func testAllSettingsPanelsFitAn800PointWindow() throws {
        let previous = iTermAdvancedSettingsModel.portraitSettingsLayout()
        iTermAdvancedSettingsModel.setPortraitSettingsLayout(true)
        defer { iTermAdvancedSettingsModel.setPortraitSettingsLayout(previous) }
        let panel = PreferencePanel.sharedInstance()
        let window = try XCTUnwrap(panel.window)
        defer { window.close() }
        window.setFrame(NSRect(x: 0, y: 0, width: 800, height: 1000), display: false)
        let root = try XCTUnwrap(panel.value(forKey: "_tabView") as? NSTabView)
        var count = 0
        func check(_ view: NSView) {
            if view.isHidden { return }
            if let box = view as? NSBox, let content = box.contentView { check(content); return }
            for child in view.subviews {
                if child.isHidden { continue }
                XCTAssertGreaterThanOrEqual(child.frame.minX, -1, "\(type(of: child))")
                XCTAssertLessThanOrEqual(child.frame.maxX, view.bounds.width + 1, "\(type(of: child)): \(child.frame) in \(view.bounds)")
                if !(child is NSControl) && !(child is NSScrollView) && !(child is NSTabView) { check(child) }
            }
        }
        func visit(_ view: NSView) {
            if let tabs = view as? NSTabView {
                for item in tabs.tabViewItems {
                    tabs.selectTabViewItem(item)
                    window.contentView?.layoutSubtreeIfNeeded()
                    if let content = item.view { visit(content) }
                }
                return
            }
            if let host = view as? iTermPortraitSettingsHost {
                count += 1
                host.layoutSubtreeIfNeeded()
                host.layout()
                if host.window === window, let content = window.contentView {
                    let visibleFrame = host.convert(host.bounds, to: content)
                    XCTAssertGreaterThanOrEqual(visibleFrame.minX, -1)
                    XCTAssertLessThanOrEqual(visibleFrame.maxX, content.bounds.width + 1,
                                            "A scroll container must fit inside the window")
                }
                check(host.originalView)
                return
            }
            for child in view.subviews { visit(child) }
        }
        visit(root)
        let profiles = try XCTUnwrap(panel.value(forKey: "_profilesViewController") as? ProfilePreferencesViewController)
        profiles.layoutForPortraitWindow()
        let list = try XCTUnwrap(profiles.value(forKey: "_profilesListView") as? NSView)
        let details = try XCTUnwrap(profiles.value(forKey: "_tabViewWrapperView") as? NSView)
        XCTAssertGreaterThanOrEqual(list.frame.minY, details.frame.maxY)
        XCTAssertGreaterThan(count, 15, "Exercise the real global and profile sub-panels")
        XCTAssertEqual(window.frame.width, 800, accuracy: 1)
        panel.showProfilesTabView(nil)
        let profileTabs = try XCTUnwrap(profiles.value(forKey: "_tabView") as? NSTabView)
        let textTab = try XCTUnwrap(profiles.value(forKey: "_textTab") as? NSTabViewItem)
        profileTabs.selectTabViewItem(textTab)
        profiles.layoutForPortraitWindow()
        window.contentView?.layoutSubtreeIfNeeded()
        let content = try XCTUnwrap(window.contentView)
        let bitmap = try XCTUnwrap(content.bitmapImageRepForCachingDisplay(in: content.bounds))
        content.cacheDisplay(in: content.bounds, to: bitmap)
        let directory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent(".build/native-screenshots")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try XCTUnwrap(bitmap.representation(using: .png, properties: [:]))
            .write(to: directory.appendingPathComponent("portrait-settings-800.png"))
    }
}

final class PreferencesSearchTests: XCTestCase {
    private var engine: iTermPreferencesSearchEngine!

    override func setUp() {
        super.setUp()
        engine = iTermPreferencesSearchEngine()
    }

    override func tearDown() {
        engine = nil
        super.tearDown()
    }

    private func document(_ displayName: String,
                          identifier: String,
                          keywordPhrases: [String] = []) -> iTermPreferencesSearchDocument {
        return iTermPreferencesSearchDocument(displayName: displayName,
                                              identifier: identifier,
                                              keywordPhrases: keywordPhrases,
                                              profileTypes: .all)
    }

    private func index(_ documents: iTermPreferencesSearchDocument...) {
        for document in documents {
            engine.addDocument(toIndex: document)
        }
    }

    private func matches(_ query: String) -> [iTermPreferencesSearchDocument] {
        return engine.documents(matchingQuery: query, allowedProfileTypes: .all)
    }

    private func identifiersMatching(_ query: String) -> Set<String> {
        return Set(matches(query).map { $0.identifier })
    }

    func testDocumentTokenization() {
        let doc = document("foo bar",
                           identifier: "id1",
                           keywordPhrases: ["lorem ipsum dolor", "sit amet"])
        let expected = ["foo", "bar", "lorem", "ipsum", "dolor", "sit", "amet"].sorted()
        XCTAssertEqual(doc.allKeywords.sorted(), expected)
    }

    func testSimple() {
        let doc1 = document("1", identifier: "id1")
        let doc2 = document("2", identifier: "id2")
        index(doc1, doc2)

        XCTAssertEqual(matches("1"), [doc1])
    }

    func testMultiword() {
        index(document("foo bar", identifier: "id1"),
              document("bar baz foo", identifier: "id2"),
              document("baz foo", identifier: "id3"))

        XCTAssertEqual(identifiersMatching("bar foo"), ["id1", "id2"])
    }

    func testPrefixMatches_SingleLetterMatchesEveryWordStartingWithIt() {
        index(document("aa ab ba", identifier: "id1"),
              document("a", identifier: "id2"),
              document("abc", identifier: "id3"))

        XCTAssertEqual(identifiersMatching("a"), ["id1", "id2", "id3"])
    }

    func testPrefixMatches_EveryQueryTokenMustMatch() {
        index(document("aa ab ba", identifier: "id1"),
              document("a", identifier: "id2"),
              document("abc", identifier: "id3"))

        XCTAssertEqual(identifiersMatching("a b"), ["id1"])
    }

    func testPrefixMatches_LongerPrefix() {
        index(document("aa ab ba", identifier: "id1"),
              document("a", identifier: "id2"),
              document("abc", identifier: "id3"))

        XCTAssertEqual(identifiersMatching("ab"), ["id1", "id3"])
    }

    func testDocumentWithKey() {
        let doc1 = document("one", identifier: "id1")
        let doc2 = document("two", identifier: "id2")
        index(doc1, doc2)

        XCTAssertEqual(engine.document(withKey: "id2"), doc2)
        XCTAssertNil(engine.document(withKey: "id3"))
    }
}
