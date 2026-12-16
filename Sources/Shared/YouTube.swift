import Foundation

/// Clicks in YouTube Studio by finding buttons by their visible name (not by screen position).
/// The JavaScript has no // comments because it is sent as one line.
enum YouTube {
    private static let lib = """
    function walk(root, out) {
      if (root.shadowRoot) walk(root.shadowRoot, out);
      var els = root.querySelectorAll('*');
      for (var i = 0; i < els.length; i++) { out.push(els[i]); if (els[i].shadowRoot) walk(els[i].shadowRoot, out); }
      return out;
    }
    function all() { return walk(document, []); }
    function vis(el) {
      if (!el.getBoundingClientRect) return false;
      var r = el.getBoundingClientRect();
      if (r.width < 2 || r.height < 2) return false;
      var s = getComputedStyle(el);
      return s.visibility !== 'hidden' && s.display !== 'none';
    }
    function norm(s) { return (s || '').replace(/\\s+/g, ' ').trim().toLowerCase(); }
    function txt(el) { return norm(el.innerText || el.textContent); }
    function lab(el) { return norm(el.getAttribute && el.getAttribute('aria-label')); }
    function on(el) { return !(el.disabled || el.getAttribute('aria-disabled') === 'true' || el.hasAttribute('disabled')); }
    function inside(el, sel) { var n = el; while (n) { if (n.matches && n.matches(sel)) return true; n = n.parentNode || n.host; } return false; }
    var CL = 'button,[role="button"],ytcp-button,ytcp-icon-button,tp-yt-paper-button,tp-yt-paper-item,[role="menuitem"],[role="menuitemradio"],[role="option"],[role="tab"],[role="radio"],a';
    var DLG = 'tp-yt-paper-dialog,[role="dialog"],ytcp-dialog';
    var POP = 'tp-yt-paper-dialog,[role="dialog"],ytcp-dialog,tp-yt-iron-dropdown,[role="listbox"],ytcp-text-menu';
    function dialogs() { return all().filter(function (el) { return el.matches && el.matches(DLG) && vis(el); }); }
    function scope(inDialog) {
      if (!inDialog) return all();
      var ds = dialogs();
      if (!ds.length) return [];
      var d = ds[ds.length - 1];
      return walk(d, [d]);
    }
    function find(names, inDialog) {
      var want = names.map(norm);
      return scope(inDialog).filter(function (el) {
        return el.matches && el.matches(CL) && vis(el) && on(el) && (want.indexOf(txt(el)) >= 0 || want.indexOf(lab(el)) >= 0);
      });
    }
    function click(names, inDialog) {
      var h = find(names, inDialog);
      if (!h.length) return 'notfound';
      var el = h[h.length - 1];
      el.scrollIntoView({block: 'center'});
      el.click();
      return 'clicked: ' + (txt(el) || lab(el));
    }
    function streams() {
      var byId = {}, order = [];
      all().forEach(function (el) {
        if (el.tagName !== 'A' || !vis(el)) return;
        var m = (el.getAttribute('href') || '').match(/\\/video\\/([\\w-]+)\\/livestreaming/);
        if (!m) return;
        var t = (el.innerText || el.getAttribute('aria-label') || el.title || '').replace(/\\s+/g, ' ').trim();
        if (!(m[1] in byId)) { byId[m[1]] = ''; order.push(m[1]); }
        if (t.length > byId[m[1]].length) byId[m[1]] = t;
      });
      return JSON.stringify(order.map(function (id) { return {id: id, title: byId[id]}; }));
    }
    function pickSunday() {
      var items = all().filter(function (el) {
        if (!el.matches || !vis(el)) return false;
        if (!el.matches('tp-yt-paper-item,[role="option"],[role="menuitem"],[role="menuitemradio"],[role="radio"],[role="listitem"],li')) return false;
        var t = txt(el);
        return t.indexOf('sunday') >= 0 && t.length < 300 && inside(el, POP);
      });
      if (!items.length) return 'notfound';
      items[0].scrollIntoView({block: 'center'});
      items[0].click();
      return 'picked: ' + txt(items[0]);
    }
    function openDropdown() {
      var ds = scope(true).filter(function (el) {
        return el.matches && vis(el) && el.matches('ytcp-dropdown-trigger,[role="combobox"],[aria-haspopup="listbox"],[aria-haspopup="true"],ytcp-select');
      });
      if (!ds.length) return 'notfound';
      ds[0].click();
      return 'opened';
    }
    function setTitle(t) {
      var boxes = scope(true).filter(function (el) { return el.id === 'textbox' && el.isContentEditable && vis(el); });
      if (!boxes.length) return 'notfound';
      var b = boxes[0];
      b.focus();
      document.execCommand('selectAll', false, null);
      document.execCommand('insertText', false, t);
      return norm(b.innerText) === norm(t) ? 'ok' : 'mismatch: ' + b.innerText;
    }
    function dialogOpen() { return dialogs().length > 0 ? 'yes' : 'no'; }
    """

    private static func call(_ t: ChromeTab, _ expr: String) async throws -> String {
        try await Chrome.js(t, "(function(){ \(lib) return \(expr); })()")
    }

    static func literal(_ s: String) -> String {
        let data = try! JSONSerialization.data(withJSONObject: s, options: .fragmentsAllowed)
        return String(data: data, encoding: .utf8)!
    }

    private static func namesLiteral(_ names: [String]) -> String {
        "[" + names.map(literal).joined(separator: ",") + "]"
    }

    /// Clicks the first visible, enabled button with one of these names. Waits up to `timeout` seconds for it.
    static func click(_ t: ChromeTab, _ names: [String], inDialog: Bool = false, timeout: Double = 15, _ r: Runner) async throws {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            try await r.checkStop()
            let res = try await call(t, "click(\(namesLiteral(names)), \(inDialog))")
            if res.hasPrefix("clicked") {
                await r.say("YouTube: \(res)")
                try await r.wait(1)
                return
            }
            await Shell.sleep(0.7)
        }
        throw StepError("Could not find the \"\(names[0])\" button in YouTube Studio.")
    }

    static func exists(_ t: ChromeTab, _ names: [String], inDialog: Bool = false) async throws -> Bool {
        try await call(t, "find(\(namesLiteral(names)), \(inDialog)).length") != "0"
    }

    static func dialogOpen(_ t: ChromeTab) async throws -> Bool {
        try await call(t, "dialogOpen()") == "yes"
    }

    struct Stream: Decodable {
        let id: String
        let title: String
    }

    /// Streams listed on the Live streaming page, in page order (upcoming streams come first).
    static func streams(_ t: ChromeTab, _ r: Runner, timeout: Double = 20) async throws -> [Stream] {
        let end = Date().addingTimeInterval(timeout)
        while Date() < end {
            try await r.checkStop()
            let json = try await call(t, "streams()")
            let list = (try? JSONDecoder().decode([Stream].self, from: Data(json.utf8))) ?? []
            if !list.isEmpty { return list }
            await Shell.sleep(1)
        }
        return []
    }

    /// Picks the first "Sunday" item in the reuse-settings list. Opens the dropdown first if needed.
    static func pickSunday(_ t: ChromeTab, _ r: Runner, timeout: Double = 15) async throws -> String {
        let end = Date().addingTimeInterval(timeout)
        var opened = false
        while Date() < end {
            try await r.checkStop()
            let res = try await call(t, "pickSunday()")
            if res.hasPrefix("picked") { return res }
            if !opened, try await call(t, "openDropdown()") == "opened" {
                opened = true
                await r.say("YouTube: opened the dropdown.")
            }
            await Shell.sleep(1)
        }
        throw StepError("Could not find a past stream with \"Sunday\" in its name in the list.")
    }

    static func setTitle(_ t: ChromeTab, _ title: String, _ r: Runner, timeout: Double = 15) async throws {
        let end = Date().addingTimeInterval(timeout)
        var last = ""
        while Date() < end {
            try await r.checkStop()
            last = try await call(t, "setTitle(\(literal(title)))")
            if last == "ok" { return }
            await Shell.sleep(1)
        }
        throw StepError("Could not set the stream title (\(last)).")
    }
}
