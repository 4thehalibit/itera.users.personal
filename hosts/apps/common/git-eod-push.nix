# git-eod-push: every weekday at 4:30 PM Central, push the commits that already
# exist in the repos listed in ~/Documents/git-eod-push.repos (one path per line).
#
# Push only, on purpose: it never commits, pulls or forces, so half-finished work
# and stray files are never swept into a commit. Repos with no upstream or with
# diverged history are skipped and reported. Uncommitted files are counted in the
# summary so they are visible at the end of the day, but left alone.
#
# The repo list lives outside this (public) repo, so no repo names live here.
# Run `git-eod-push --dry-run` to see what it would push without pushing.
#
# USER timer (not system) so it can reach the session bus for notify-send and use
# the user's own ~/.ssh config and keys. Persistent=true runs a missed push on the
# next login when the laptop was off or asleep at 4:30.
{ pkgs, lib, ... }:
let
  gitEodPush = pkgs.writeShellScriptBin "git-eod-push" ''
    export PATH=${lib.makeBinPath [ pkgs.git pkgs.openssh pkgs.coreutils pkgs.libnotify ]}:$PATH
    list="$HOME/Documents/git-eod-push.repos"
    log_dir="$HOME/.local/state/git-eod-push"
    mkdir -p "$log_dir"
    log="$log_dir/$(date +%F).log"
    dry=0
    if [ "$#" -gt 0 ] && [ "$1" = "--dry-run" ]; then dry=1; fi
    # BatchMode: never sit on a password or host key prompt from a timer.
    export GIT_SSH_COMMAND='ssh -o BatchMode=yes -o ConnectTimeout=10'

    say() { echo "$(date +%T) $*" | tee -a "$log"; }

    pushed=0; failed=0; skipped=0; dirty=0
    if [ ! -r "$list" ]; then say "no repo list at $list"; exit 1; fi
    say "start$([ "$dry" = 1 ] && echo ' (dry run)')"

    while IFS= read -r line || [ -n "$line" ]; do
      case "$line" in ""|"#"*) continue ;; esac
      repo="$line"
      case "$repo" in "~/"*) repo="$HOME/$(printf '%s' "$repo" | cut -c3-)" ;; esac
      name=$(basename "$repo")

      if [ ! -d "$repo/.git" ]; then say "$name: not a git repo, skipped"; skipped=$((skipped + 1)); continue; fi
      branch=$(git -C "$repo" branch --show-current)
      if [ -z "$branch" ]; then say "$name: detached HEAD, skipped"; skipped=$((skipped + 1)); continue; fi
      if ! git -C "$repo" rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then
        say "$name: $branch has no upstream, skipped"; skipped=$((skipped + 1)); continue
      fi
      # A fetch is read-only on the remote and tells us if we are ahead, behind or both.
      if ! timeout 30 git -C "$repo" fetch --quiet 2>>"$log"; then
        say "$name: remote unreachable, skipped"; failed=$((failed + 1)); continue
      fi
      counts=$(git -C "$repo" rev-list --left-right --count '@{u}...HEAD')
      behind=$(printf '%s' "$counts" | cut -f1)
      ahead=$(printf '%s' "$counts" | cut -f2)
      changed=$(git -C "$repo" status --porcelain | wc -l)
      if [ "$changed" -gt 0 ]; then dirty=$((dirty + 1)); fi
      note=""
      if [ "$changed" -gt 0 ]; then note=" ($changed uncommitted file(s) left alone)"; fi

      if [ "$ahead" -eq 0 ]; then
        say "$name: nothing to push$note"
      elif [ "$behind" -gt 0 ]; then
        say "$name: diverged (ahead $ahead, behind $behind), skipped, resolve by hand$note"
        failed=$((failed + 1))
      elif [ "$dry" = 1 ]; then
        say "$name: would push $ahead commit(s)$note"
      elif out=$(timeout 60 git -C "$repo" push --quiet 2>&1); then
        say "$name: pushed $ahead commit(s)$note"; pushed=$((pushed + ahead))
      else
        say "$name: push FAILED: $(printf '%s' "$out" | head -n 1)"; failed=$((failed + 1))
      fi
    done < "$list"

    say "done: pushed $pushed commit(s), $failed need attention, $skipped skipped, $dirty repo(s) with uncommitted changes"
    if [ "$dry" = 0 ] && { [ "$pushed" -gt 0 ] || [ "$failed" -gt 0 ] || [ "$dirty" -gt 0 ]; }; then
      urgency=normal; if [ "$failed" -gt 0 ]; then urgency=critical; fi
      notify-send -a git-eod-push -u "$urgency" "git-eod-push" \
        "pushed $pushed commit(s), $failed need attention, $dirty repo(s) with uncommitted changes. Log: $log" || true
    fi
    [ "$failed" -eq 0 ]
  '';
in
{
  environment.systemPackages = [ gitEodPush ];

  systemd.user.services.git-eod-push = {
    description = "Push existing commits in the listed repos at end of day";
    # notify-send needs the session bus; point at it explicitly (%t = /run/user/UID).
    environment.DBUS_SESSION_BUS_ADDRESS = "unix:path=%t/bus";
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${gitEodPush}/bin/git-eod-push";
    };
  };

  systemd.user.timers.git-eod-push = {
    description = "Weekday 4:30 PM push of existing commits";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "Mon..Fri 16:30"; # America/Chicago (the system time zone)
      Persistent = true;
      AccuracySec = "1min";
    };
  };
}
