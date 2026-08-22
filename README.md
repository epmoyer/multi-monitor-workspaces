# Multi Monitor Workspaces

🔴 Currently under development. It works, but I am still refining it. 🔴

Numbered workspace indicators (1–9) for the [Omarchy](https://omarchy.org/) shell bar, with per-monitor awareness.

![Preview](preview.png)

## Behavior

Every workspace 1–20 shows its number. On top of that:

- **On this bar's monitor** — the number is drawn inside a box.
- **Active** (the visible workspace on this bar's monitor) — the box is filled and the number is inverted (secondary-on-primary, following bar theming).
- **No windows** — the number is dimmed (~50%) to signal the workspace is empty. An active-but-empty workspace is therefore a solid filled box with a dimmed inverted number.
- Workspaces on other monitors show as a plain number (dimmed if empty), with no box.

## Install

```bash
omarchy plugin add https://github.com/epmoyer/multi-monitor-workspaces.git --enable
omarchy plugin disable omarchy.workspaces
```

## Remove

```bash
omarchy plugin enable omarchy.workspaces
omarchy plugin remove multi.monitor.workspaces
```

## Requirements

- Omarchy Quattro
