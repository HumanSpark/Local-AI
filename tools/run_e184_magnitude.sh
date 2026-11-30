#!/usr/bin/env bash
# File: tools/run_e184_magnitude.sh
# Purpose: E184 - bring the Magnitude engine up on benchhost in one relay window (up), and always tear it down (down).
# Project: sparkbench | Date: 2026-11-26
#
# Overview: results/e184-prereg.md. `up`: preflight (GPU idle, download gate check of the image, model dir present),
# relay idle-down, GTT baseline, start the pinned Magnitude image (Vulkan via /dev/dri, container memory cap MEM,
# model dir read-only at /models, fresh data dir, API on 127.0.0.1:10100 with a per-run random key in
# var/e184/key, mode 0600, never printed), wait for the service, then start a WATCHDOG that (a) kills the container
# if GTT passes GTT_KILL_MIB (default 61440 = 60 GiB, the F193 line: the owner may not be at the power button) and
# (b) runs `down` after WATCH_MAX_S (default 5400 s) no matter what, so production is never left down.
# `down`: stop and remove the container, kill the watchdog, relay up, prove it with the production probe.
# Model loading and the speed runs are done by hand between up and down (Magnitude assigns model IDs at scan time).
set -uo pipefail
REPO=/home/bench/sparkbench
OUT=$REPO/results/e184
LOG=$OUT/window.log
WINDOW=/usr/local/sbin/relay_bench_window.sh
IMG=docker.io/magnitudedev/magnitude@sha256:c5de0c6e55e25922d7c7d55162982ff17c45c51d7b2e3099954aff994bff2264
MODEL_DIR=/opt/models/staging/qwen3.8-flash-next-udq4kxl
DATA=$REPO/var/e184/data
KEYF=$REPO/var/e184/key
NAME=e184-magnitude
MEM=${MEM:-48g}
GTT_KILL_MIB=${GTT_KILL_MIB:-61440}
WATCH_MAX_S=${WATCH_MAX_S:-5400}
mkdir -p "$OUT" "$DATA"
stamp() { printf '%s %s\n' "$(date -Is)" "$*" | tee -a "$LOG"; }
gtt() { echo $(( $(cat /sys/class/drm/card0/device/mem_info_gtt_used) >> 20 )); }

down() {
  stamp "down: stopping $NAME"
  [ -f "$OUT/watchdog.pid" ] && kill "$(cat "$OUT/watchdog.pid")" 2>/dev/null
  rm -f "$OUT/watchdog.pid"
  podman rm -f -t 20 "$NAME" >/dev/null 2>&1
  # Capture first, then grep: `status` exits non-zero while the window is open, and under pipefail the pipeline
  # `status | grep -q` then reads as "not open" - down skipped the restore on 2026-11-26 17:10Z (and so would the
  # watchdog's 90-min safety net). Production stayed down ~80 s until restored by hand.
  local st
  st=$(sudo -n "$WINDOW" status 2>&1 || true)  # exit status deliberately ignored: the TEXT is the authority
  if grep -q 'maintenance flag: SET' <<<"$st"; then
    sudo -n "$WINDOW" up 2>&1 | tee -a "$LOG"
    for _ in $(seq 1 24); do
      if timeout 120 python3 "$REPO/tools/production_probe.py" --dry-run --only code >>"$LOG" 2>&1; then
        stamp "relay restored, VERIFIED by production probe (code)"; return 0; fi
      sleep 15
    done
    stamp "WARNING: production probe failing 6+ min after up. hint: sudo $WINDOW up; $WINDOW status"; return 1
  fi
  stamp "down: window was not open; nothing to restore"
}

up() {
  if [ -n "$(podman ps -q)" ] || pgrep -x llama-server >/dev/null || pgrep -f 'sparkscene.*pipeline.py' >/dev/null; then
    stamp "REFUSED: GPU busy (container, llama-server or sparkscene). hint: ask scene for GPU free"; exit 2; fi
  python3 "$REPO/tools/download_gate.py" check "$IMG" || { stamp "REFUSED: download gate (image)"; exit 2; }
  [ -r "$MODEL_DIR/Qwen3.8-Flash-Next-UD-Q4_K_XL-00001-of-00004.gguf" ] || { stamp "REFUSED: model dir missing"; exit 2; }
  stamp "E184 up: kernel $(uname -r) | livepatch $(canonical-livepatch status 2>/dev/null | awk '/state:/{print $2; exit}') | MEM=$MEM GTT_KILL_MIB=$GTT_KILL_MIB"
  sudo -n "$WINDOW" idle-down 2>&1 | tee -a "$LOG"; rc=${PIPESTATUS[0]}
  [ "$rc" -eq 0 ] || { stamp "REFUSED: idle-down rc=$rc"; exit 3; }
  sleep 20
  stamp "GTT baseline $(gtt) MiB"
  ( umask 077; python3 -c "import secrets; print(secrets.token_hex(32), end='')" > "$KEYF" )
  podman run -d --rm --init --pull=never --name "$NAME" \
    --device /dev/dri --group-add keep-groups --userns=keep-id:uid=1000,gid=1000 \
    -m "$MEM" --security-opt no-new-privileges:true \
    -e DO_NOT_TRACK=1 --env-file <(printf 'MAGNITUDE_NETWORK_KEY=%s\n' "$(cat "$KEYF")") \
    -p 127.0.0.1:10100:10100 \
    --mount "type=bind,src=$MODEL_DIR,dst=/models,readonly" -v "$DATA:/data" \
    "$IMG" >>"$LOG" 2>&1 || { stamp "FATAL podman run failed"; down; exit 1; }
  (podman logs -f "$NAME" >>"$OUT/server.log" 2>&1 &)
  # Watchdog: detached so it outlives this shell and the session.
  nohup setsid bash -c "
    t0=\$(date +%s)
    while true; do
      g=\$(( \$(cat /sys/class/drm/card0/device/mem_info_gtt_used) >> 20 ))
      if [ \"\$g\" -gt $GTT_KILL_MIB ]; then echo \"\$(date -Is) WATCHDOG: GTT \$g MiB > $GTT_KILL_MIB - killing $NAME (F193 line)\" >> '$LOG'; podman kill $NAME >/dev/null 2>&1; fi
      if [ \$(( \$(date +%s) - t0 )) -gt $WATCH_MAX_S ]; then echo \"\$(date -Is) WATCHDOG: $WATCH_MAX_S s elapsed - running down\" >> '$LOG'; '$0' down; exit 0; fi
      sleep 2
    done" >/dev/null 2>&1 &
  echo $! > "$OUT/watchdog.pid"
  stamp "container started; watchdog pid $(cat "$OUT/watchdog.pid")"
  for _ in $(seq 1 120); do
    if podman exec "$NAME" magnitude status >/dev/null 2>&1; then stamp "service answering"; break; fi
    sleep 5
  done
  podman exec "$NAME" magnitude hardware 2>&1 | tee "$OUT/hardware.txt" | tee -a "$LOG"
}

case "${1:-}" in
  up) up ;;
  down) down ;;
  *) echo "usage: $0 up|down   (MEM=48g GTT_KILL_MIB=61440 WATCH_MAX_S=5400)" >&2; exit 2 ;;
esac
