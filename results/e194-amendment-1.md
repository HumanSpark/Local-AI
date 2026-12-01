<!--
# File: results/e194-amendment-1.md
# Purpose: Amendment 1 to the frozen E194 prereg, declared before any E194 model call.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: The prereg's quiet gate (1-minute load average < 4, max 30 min wait, then run anyway) would have run E194
# at load ~125 on 2026-12-01 08:14Z (16 headless-Chrome renders and a Blender clip from other sessions), repeating
# the contamination E194 exists to remove. Declared at 07:59Z with no E194 call made (no raw-r* directory exists).
-->

# E194 amendment 1 - wait for a quiet CPU instead of running anyway

- Each round's gate waits up to 8 h (was 30 min) for the 1-minute load average < 4. If it is still not quiet after
  8 h, that round is skipped (not run loaded) and the result says so.
- Predictions, arms, prompts and fields are unchanged.
- The day chain also waits for load average < 8 before E192 and E193 (their preregs name no load condition; this
  only removes a confound, and the load at each start is logged).
