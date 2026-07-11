#!/usr/bin/env fish

# Ensure jq is available for safe JSON parsing
if not command -q jq
    notify-send "Error" "Package 'jq' is required for JSON parsing. Install it via your package manager." >&2
    exit 1
end

# 1. Extract logical resolution from the focused output
set -l log_dims (niri msg -j focused-output | jq -r '.logical.width, .logical.height')
set -l log_w $log_dims[1]
set -l log_h $log_dims[2]

# 2. Extract current window size from the focused window
set -l win_dims (niri msg -j focused-window | jq -r '.layout.window_size[0], .layout.window_size[1]')
set -l win_w $win_dims[1]
set -l win_h $win_dims[2]

# Validate parsing
if test -z "$log_w"; or test -z "$win_w"
    notify-send "Error" "Failed to parse dimensions from niri JSON output." >&2
    exit 1
end

# Tolerance accounts for gaps, borders, and fractional scaling rounding.
# Adjust if your niri config uses unusually large gaps (>100px).
set -l tolerance 100

# Calculate size differences (niri outputs integers, so results are integers)
set -l dw (math "$log_w - $win_w")
set -l dh (math "$log_h - $win_h")

# 3. Determine state and cycle accordingly
if test "$dw" -eq 0; and test "$dh" -eq 0
    # State: Fullscreen (exact match) -> Reset to normal tiled
    niri msg action maximize-column
    niri msg action fullscreen-window
else if test "$dw" -le "$tolerance"; and test "$dh" -le "$tolerance"
    # State: Maximized (within tolerance of logical size) -> Go fullscreen
    niri msg action fullscreen-window
else
    # State: Normal / Tiled -> Maximize
    niri msg action maximize-column
end
