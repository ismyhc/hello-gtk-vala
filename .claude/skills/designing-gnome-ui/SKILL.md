---
name: designing-gnome-ui-vala
description: Use when designing, implementing, or modifying UI for GNOME apps in Vala; before writing UI code; when reviewing existing UI for HIG compliance; when working with GTK 4/libadwaita in Vala
---

# Designing GNOME UI (Vala)

Design GNOME UIs that are HIG-compliant, polished, and user-centered.

**Core principle:** No UI code without design decisions. Pattern selection and quality verification happen before implementation.

**Quality layers:** Compliance (follows HIG) → Polish (feels premium) → Rigor (handles edge cases)

**Companion skill:** For app architecture (lifecycle, threading, GSettings, actions, packaging), use `developing-gtk-apps-vala`.

## What's New (libadwaita 1.6-1.8)

| Need | Widget/API | Notes |
|------|------------|-------|
| Exclusive toggles (view mode) | `Adw.ToggleGroup` | Replaces multiple `Gtk.ToggleButton` |
| Loading indicator | `Adw.Spinner` | Works with animations disabled |
| Persistent bottom controls | `Adw.BottomSheet` | Music player, persistent actions |
| Wrapping content (tags) | `Adw.WrapBox` | Auto-wraps like text |
| Inline view switching | `Adw.InlineViewSwitcher` | For cards, sidebars |
| Keyboard shortcuts | `Adw.ShortcutsDialog` | Replaces deprecated `Gtk.ShortcutsWindow` |
| System accent color | Automatic | Apps follow desktop preference via portal |
| System fonts | `Adw.StyleManager` | Access monospace/document fonts |

**Deprecations:** `.dim-label` → use `.dimmed` class

```vala
// AdwToggleGroup - view mode switching
var toggle_group = new Adw.ToggleGroup ();
toggle_group.add (new Adw.Toggle () { icon_name = "view-grid-symbolic", name = "grid" });
toggle_group.add (new Adw.Toggle () { icon_name = "view-list-symbolic", name = "list" });
toggle_group.notify["active-name"].connect (() => {
    set_view (toggle_group.active_name);
});
header.pack_start (toggle_group);

// AdwBottomSheet - music player controls
var bottom_sheet = new Adw.BottomSheet ();
bottom_sheet.content = main_content;
bottom_sheet.sheet = player_controls;
bottom_sheet.open = true;
window.content = bottom_sheet;

// AdwWrapBox - tag display
var wrap_box = new Adw.WrapBox () { spacing = 6 };
string[] tags = { "Vala", "GTK", "GNOME", "libadwaita" };
foreach (var tag in tags) {
    var chip = new Gtk.Label (tag);
    chip.add_css_class ("chip");
    wrap_box.append (chip);
}

// System fonts (1.7+) - for code editors, document views
var style_manager = Adw.StyleManager.get_default ();
string mono_font = style_manager.monospace_font_name;  // User's preferred mono font
string doc_font = style_manager.document_font_name;    // User's preferred document font
// Also available as CSS: --monospace-font-family, --document-font-family
```

## The Process

```dot
digraph gnome_ui_process {
    rankdir=LR;
    node [shape=box];

    "UI Task" -> "1. Context" -> "2. Patterns" -> "3. Details" -> "4. Checklist" -> "Implement";
    "4. Checklist" -> "2. Patterns" [label="issues" style=dashed];
}
```

1. **Context:** User goal, app type, constraints (screen size, input)
2. **Patterns:** Select containers, navigation, controls, feedback
3. **Details:** Typography, spacing, icons, writing style
4. **Checklist:** Verify compliance, polish, rigor before code

## Container Selection

```dot
digraph containers {
    rankdir=TB;
    node [shape=box];

    "Building what?" [shape=diamond];
    "AdwApplicationWindow + HeaderBar" [style=filled fillcolor=lightgreen];
    "AdwPreferencesWindow" [style=filled fillcolor=lightgreen];
    "AdwDialog" [style=filled fillcolor=lightgreen];

    "Building what?" -> "AdwApplicationWindow + HeaderBar" [label="main window"];
    "Building what?" -> "AdwPreferencesWindow" [label="settings"];
    "Building what?" -> "AdwDialog" [label="modal action"];
}
```

| Scenario | Default | Notes |
|----------|---------|-------|
| App window | `Adw.ApplicationWindow` + `Adw.HeaderBar` | Remember user size, start ~800x600 |
| Settings | `Adw.PreferencesWindow` | Handles groups, search, subpages |
| List of items | `Adw.PreferencesGroup` with rows | Boxed list style |
| Primary action | Single button, header bar end | `suggested-action` class if emphasized |
| Destructive action | `destructive-action` class | Requires undo or confirmation |

## Navigation Selection

| Structure | Default Pattern |
|-----------|-----------------|
| Single view | None needed |
| 2-4 views | `Adw.ViewSwitcher` in header bar |
| Many/dynamic views | `Adw.NavigationSplitView` (sidebar) |
| Hierarchical | `Adw.NavigationView` (drill-down) |

## Control Defaults

| Need | Default | Avoid |
|------|---------|-------|
| On/Off | `Adw.SwitchRow` | Checkbox for settings |
| Choose one (few) | `Adw.ComboRow` | Radio buttons outside dialogs |
| Choose one (many) | `Adw.ComboRow` + search | Long unsearchable dropdowns |
| Text input | `Adw.EntryRow` | Bare `Gtk.Entry` |
| Multiline text | `Gtk.TextView` + `card` class | Bare unstyled text view |
| Number | `Adw.SpinRow` | Text entry for numbers |
| Date | `Gtk.Calendar` in popover | Text entry for dates |
| Action in list | `Adw.ActionRow` + suffix button | Multiple buttons per row |
| Search | `Gtk.SearchBar` + toggle button | Always-visible search box |

### Search Bar Pattern

```vala
// Search bar slides down from header, toggle with button or Ctrl+F
var search_bar = new Gtk.SearchBar ();
var search_entry = new Gtk.SearchEntry ();
search_bar.child = search_entry;
search_bar.connect_entry (search_entry);
search_bar.set_key_capture_widget (window);  // Type-to-search

// Toggle button in header bar
var search_btn = new Gtk.ToggleButton () { icon_name = "system-search-symbolic" };
search_btn.tooltip_text = "Search";
search_bar.bind_property ("search-mode-enabled", search_btn, "active",
    BindingFlags.BIDIRECTIONAL | BindingFlags.SYNC_CREATE);
header.pack_end (search_btn);
toolbar_view.add_top_bar (search_bar);
```

### Form Validation Pattern

```vala
// Use error CSS class on invalid fields
private bool validate_entry (Adw.EntryRow row) {
    string text = row.text;
    if (text == null || text.length < 3) {
        row.add_css_class ("error");
        row.tooltip_text = "Name must be at least 3 characters";
        return false;
    }
    row.remove_css_class ("error");
    row.tooltip_text = "";
    return true;
}

name_row.changed.connect (() => validate_entry (name_row));
```

**Validation timing:** On change for format checks, on focus-out for expensive checks, on submit for final validation.

## List Widget Selection

| Content | Widget | Why |
|---------|--------|-----|
| Settings/preferences | `Adw.PreferencesGroup` | Boxed list style, handles rows |
| Navigation list (sidebar) | `Gtk.ListBox` | Selection support, activatable rows |
| Large/dynamic data | `Gtk.ListView` | Virtual scrolling, performance |
| Grid of items | `Gtk.GridView` | Thumbnail grids, icon views |

**Selection modes:** Use `Gtk.SingleSelection` for navigation, `Gtk.MultiSelection` for bulk actions. Toggle selection mode with header bar button + action bar for bulk operations. See reference for code patterns.

## Iconography

**Rules:**
- Symbolic icons only (outline, monochrome) - never full-color in UI
- Source from GNOME Icon Library (`icon-library` app)
- Header bar: icon-only buttons, always add tooltips
- Naming: `action-object-symbolic` (e.g., `list-add-symbolic`)
- **Dynamic icons:** Update icon name based on state (e.g., `user-trash-symbolic` → `user-trash-full-symbolic`)

| Action | Icon |
|--------|------|
| Add/New | `list-add-symbolic` |
| Delete | `user-trash-symbolic` |
| Settings | `emblem-system-symbolic` |
| Menu | `open-menu-symbolic` |
| Search | `system-search-symbolic` |
| Edit | `document-edit-symbolic` |
| Back | `go-previous-symbolic` |
| Drill-down | `go-next-symbolic` |
| Sync | `emblem-synchronizing-symbolic` |
| Offline | `network-offline-symbolic` |
| Warning | `dialog-warning-symbolic` |
| Error | `dialog-error-symbolic` |
| Select mode | `selection-mode-symbolic` |
| Check/Done | `emblem-ok-symbolic` |
| Close | `window-close-symbolic` |
| Refresh | `view-refresh-symbolic` |

## Feedback Selection

```dot
digraph feedback {
    rankdir=TB;
    node [shape=box];

    "What happened?" [shape=diamond];
    "Transient or persistent?" [shape=diamond];
    "AdwToast" [style=filled fillcolor=lightgreen label="AdwToast (default)"];
    "AdwBanner" [style=filled fillcolor=lightyellow];
    "AdwDialog" [style=filled fillcolor=lightpink];
    "Progress/Spinner" [style=filled fillcolor=lightblue];

    "What happened?" -> "Transient or persistent?" [label="state/error"];
    "What happened?" -> "AdwDialog" [label="needs decision"];
    "What happened?" -> "Progress/Spinner" [label="ongoing operation"];
    "Transient or persistent?" -> "AdwToast" [label="transient event"];
    "Transient or persistent?" -> "AdwBanner" [label="persistent state"];
}
```

| Scenario | Default | Details |
|----------|---------|---------|
| Action done | `Adw.Toast` | Short message, optional undo |
| Destructive action | `Adw.Toast` + undo | Prefer over confirmation dialog |
| Error (recoverable) | `Adw.Toast` | Brief, auto-retry silently |
| Error (blocking) | `Adw.Dialog` | Explain problem and required fix |
| Persistent state | `Adw.Banner` | Offline, degraded mode, auth required |
| Needs decision | `Adw.Dialog` | Conflicts, irreversible actions |
| Short wait (<5s) | `Adw.Spinner` | No progress bar |
| Long operation (>30s) | Progress bar + text | "13 of 42 processed" |

**Error escalation:** Toast (transient) → Banner (persists) → Dialog (requires action)
- Network blip: Toast, auto-retry
- Prolonged offline: Banner with "Retry" button
- Auth expired: Dialog + Banner until resolved

**Dialog rules:**
- Cancel button first (left), action button last (right)
- Specific verbs ("Delete", "Save"), never "OK" or "Yes"
- Destructive actions use `destructive-action` style

**Context menus:** Use `Gtk.PopoverMenu` for right-click actions (remove, rename, properties). Keep menus short; move complex actions to dialogs.

### Empty State Pattern

```vala
// Show placeholder when list is empty
var empty_state = new Adw.StatusPage () {
    icon_name = "folder-symbolic",
    title = "No Projects",
    description = "Create a project to get started"
};
var create_btn = new Gtk.Button.with_label ("Create Project");
create_btn.add_css_class ("pill");
create_btn.add_css_class ("suggested-action");
empty_state.child = create_btn;

// Use stack to switch between list and empty state
stack.add_named (list_view, "content");
stack.add_named (empty_state, "empty");
stack.visible_child_name = model.get_n_items () == 0 ? "empty" : "content";
```

## Quality Checklist

**Create TodoWrite items for each applicable check before implementing.**

### Layer 1: Compliance

- [ ] Correct container type and header bar structure
- [ ] Navigation pattern matches content structure
- [ ] Standard widgets used (not custom where native exists)
- [ ] Symbolic icons from GNOME Icon Library
- [ ] Typography uses style classes (`title-1`, `heading`, `body`, `caption`)
- [ ] Libadwaita spacing defaults (no custom margins)
- [ ] Header capitalization for labels, sentence for descriptions

### Layer 2: Polish

- [ ] Clear visual hierarchy - important elements prominent
- [ ] Controls and text properly aligned
- [ ] Consistent patterns throughout
- [ ] Empty states have placeholder page (icon + message + action)
- [ ] Loading states show spinner/skeleton, never frozen UI
- [ ] Smooth resize and view transitions
- [ ] Comfortable density - not cramped, not sparse

### Layer 3: Rigor

- [ ] All controls keyboard-accessible (Tab, Enter, Space)
- [ ] All elements have accessible names for screen readers
- [ ] Works with high contrast (`GTK_THEME=Adwaita:hc`)
- [ ] Works with 200% text scaling
- [ ] Error handling for every input/action
- [ ] Edge cases handled (empty lists, long text, missing data)
- [ ] Destructive actions have undo where possible
- [ ] Responsive: works at 800x600, adapts to larger

## Accessibility Quick Check

```bash
# Test high contrast
GTK_THEME=Adwaita:hc ./myapp

# Test large text (set in GNOME Settings > Accessibility first)

# Test with screen reader
orca &
./myapp

# Keyboard-only: unplug mouse, navigate entire app with Tab/Enter/Space
```

**Code:** Set accessible labels for icon-only buttons and images:
```vala
button.update_property (
    { Gtk.AccessibleProperty.LABEL },
    { "Add new item" }
);
image.update_property (
    { Gtk.AccessibleProperty.LABEL },
    { "Project thumbnail" }
);
```

## Red Flags - STOP

- Custom styling where libadwaita has a pattern
- Multiple "suggested" or "destructive" buttons per view
- Confirmation dialogs for reversible actions (use undo)
- Text over images or textured backgrounds
- Non-GNOME icons without strong justification
- Missing tooltips on icon-only header bar buttons
- Generic labels ("OK", "Yes", "No", "Submit")
- Frozen UI during operations (missing loading states)

## Reference Files

| Need | File |
|------|------|
| Basic UI patterns | `gnome-hig-reference.md` |
| Advanced patterns | `gnome-advanced-patterns.md` |

**gnome-hig-reference.md** - Read for most apps:
- Container, navigation, control, feedback patterns with code
- Search bar, form validation, **filter models**, grid views, selection modes
- File chooser dialogs, dark/light mode, responsive breakpoints
- Primary menu structure, About dialog, Shortcuts window
- Typography, writing style, **CSS color variables**, common mistakes
- **Accessibility testing** commands (high contrast, screen reader)
- **Phone/tablet breakpoints**, adaptive layouts

**gnome-advanced-patterns.md** - Read when building:
- Drag & drop (reordering, file drops, cross-widget DnD)
- Undo/Redo (command pattern, history management)
- Tabs (AdwTabView, multi-document apps)
- System notifications (GNotification vs Toast)
- Media display (image viewers, video controls, **pinch-to-zoom gestures**)
- Split/Paned views (resizable panels)
- Welcome/Onboarding (first-run, feature callouts)
- Popovers (tool palettes, color pickers)
- **Keyboard shortcuts** (mnemonics, shortcut controllers)
