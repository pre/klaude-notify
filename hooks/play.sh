#!/usr/bin/env bash
# Play a wav with the platform player. Usage: play.sh <sound> /path/to/file.wav
# <sound> is completion, waiting1 or waiting2. Silent while /tmp/claude-mute
# exists or when the sound is in the sounds-off file; volume from
# /tmp/claude-volume. See sound.sh.
set -u
sound=$1
wav=$2
[ -f "$wav" ] || exit 0

offfile="${CLAUDE_SOUNDS_OFF:-$(dirname "$0")/../klaude-sounds-off}"
grep -qx "$sound" "$offfile" 2>/dev/null && exit 0

mutefile=/tmp/claude-mute
if [ -f "$mutefile" ]; then
  until=$(cat "$mutefile" 2>/dev/null)
  case "$until" in
    '' | *[!0-9]*) exit 0 ;;
  esac
  [ "$until" -gt "$(date +%s)" ] && exit 0
  rm -f "$mutefile"
fi

vol=$(cat /tmp/claude-volume 2>/dev/null)
case "$vol" in
  '' | *[!0-9.]*) vol=0.1 ;;
esac

[ -n "${CLAUDE_PLAY_DRYRUN-}" ] && { echo "play $wav vol=$vol"; exit 0; }

# install.sh copies the WSL or the Linux player here.
exec "$(dirname "$0")/player.sh" "$wav" "$vol"
