eval "$(starship init zsh)"
eval "$(mise activate zsh)"

source $HOME/.devcontainer.sh

export EDITOR="nvim"

# Created by `pipx` on 2023-03-17 15:08:28
export PATH="$PATH:/Users/marcus/.local/bin"

alias singularity="docker run --privileged --rm --platform=linux/amd64 --network=host -it -v $PWD:/data -w /data quay.io/singularity/singularity:v4.1.0"
alias lg="lazygit"

# Dedicated omp terminal window on workspace 8.
# Launches the Ghostty binary directly, NOT via `open -n`: macOS's
# Gatekeeper "allow Ghostty to run omp" verdict re-dispatches the
# original LaunchServices launch event, and `open -n` replays it as a
# whole second instance (second window). Direct exec has no
# LaunchServices event to replay, so a second window can't happen.
# AeroSpace's generic Ghostty rule parks new windows on workspace 1,
# so this function moves its own instance's windows to 8. Calling omp8
# again just focuses the existing omp window instead of spawning more.
omp8() {
  local g=/Applications/Ghostty.app/Contents/MacOS/ghostty
  local bin pid wid new w i
  wid=$(aerospace list-windows --monitor all --format '%{window-id} %{window-title}' |
        awk '/⟢ omp$/ {print $1; exit}')
  if [[ -n $wid ]]; then
    aerospace focus --window-id "$wid"
    return
  fi
  bin=$(command -v omp)
  "$g" --title='⟢ omp' -e "$bin" "$@" &
  pid=$!
  for i in {1..30}; do
    new=$(aerospace list-windows --monitor all --format '%{window-id} %{app-pid}' |
          awk -v p="$pid" '$2 == p {print $1}')
    [[ -n $new ]] && break
    sleep 0.1
  done
  while IFS= read -r w; do
    [[ -n $w ]] && aerospace focus --window-id "$w" && aerospace move-node-to-workspace 8
  done <<< "$new"
}

eval "$(zoxide init zsh)"

