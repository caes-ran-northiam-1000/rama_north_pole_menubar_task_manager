# Rama North Pole Tasks Manager

A macOS menu bar task manager. Bundle ID: `com.ramanorthpolemenubartaskmanager.rama`

## Features
- Menu bar icon opens a task popover.
- Add tasks from the input field (Return or Add).
- Folders/workspaces: switch from the header menu, create with "New Folder…", delete from the same menu.
- Open / Completed tabs, with "Clear all" for completed tasks (confirmation required).
- Info button on each task opens a notes box and subtask list.
- Subtasks: add, check off, and delete. Subtask completion does not auto-complete the parent.
- Data is saved as JSON in `~/Library/Application Support/com.ramanorthpolemenubartaskmanager.rama/data.json`.

## Build (on a Mac with Xcode command line tools)
    ./build.sh

Produces `build/Rama North Pole Tasks Manager.app` and a zipped copy. Open the app from Finder. It has no Dock icon, so look for the checklist icon in the menu bar.

To regenerate the icon: `python3 Tools/make_icon.py` (requires Pillow), then rebuild.

## Requirements
macOS 13 Ventura or later, Swift 5.9+.

## Menu-bar-only mode
Settings → Side Panel: turn off "Open when pointer touches the edge" and "Open with shortcut" and only the menu bar icon opens the panel. Turning them off also removes the mouse listener and unregisters the hotkey.
