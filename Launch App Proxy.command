#!/bin/bash
cd "$(dirname "$0")" || exit 1
fail() { echo "$1"; read -r -p "Press Return to exit."; exit 1; }
rows=()
while IFS= read -r row || [[ -n "$row" ]]; do
  row=${row%$'\r'}
  case "$row" in
    ""|"#"*) continue ;;
    "["*"]") index=${#rows[@]}; rows+=("${row:1:${#row}-2}"); paths[index]=""; modes[index]="" ;;
    *"|"*) IFS='|' read -r label win path kind <<< "$row"; index=${#rows[@]}; rows+=("$label"); paths[index]="$path"; modes[index]="$kind" ;;
    *=*) key=${row%%=*}; key=${key//[[:space:]]/}; value=${row#*=}; value=${value#"${value%%[![:space:]]*}"}
         [[ -n "$index" ]] || fail "Missing app section"
         case "$key" in macos) paths[index]="$value";; mode) modes[index]="$value";; windows) ;; *) fail "Unknown key: $key";; esac ;;
    *) fail "Invalid apps.conf line: $row" ;;
  esac
done < apps.conf
i=1
(( ${#rows[@]} )) || fail "Empty apps.conf"
if (( ${#rows[@]} > 1 )); then
  for row in "${rows[@]}"; do echo "$i. ${row%%|*}"; ((i++)); done
  read -r -p "Choose apps (e.g. 1,3): " i
fi
if (( ${#rows[@]} < 10 )) && [[ "$i" =~ ^[1-9]{2,}$ ]]; then
  i=$(echo "$i" | sed 's/./&,/g;s/,$//')
fi
[[ "$i" =~ ^[1-9][0-9]*([[:space:]]*,[[:space:]]*[1-9][0-9]*)*$ ]] || fail "Invalid selection"
IFS=, read -ra indices <<< "${i//[[:space:]]/}"
for i in "${indices[@]}"; do (( i <= ${#rows[@]} )) || fail "Invalid selection"; done
launch_arg=""
seen=","
for i in "${indices[@]}"; do
  [[ "$seen" == *",$i,"* ]] && continue
  seen+="$i,"
name=${rows[i-1]}
app=${paths[i-1]}
mode=${modes[i-1]}
bin=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$app/Contents/Info.plist") || fail "Check application path in apps.conf"
exe="$app/Contents/MacOS/$bin"
[[ -x "$exe" ]] || fail "Executable missing"
ps -axo comm= | grep -Fxq "$exe" && { echo "$name already running. Skipping."; continue; }
if [[ -z "$launch_arg" ]]; then
  settings=$(scutil --proxy) || fail "Cannot read system proxy settings"
  field() { awk -v k="$1" '$1==k {print $3; exit}' <<< "$settings"; }
  if [[ $(field HTTPEnable) != 1 ]]; then
    answer=$(osascript -e 'button returned of (display dialog "当前系统 HTTP 代理未开启。是否不走代理启动所选软件？ / System HTTP proxy is off. Launch without a proxy?" buttons {"退出 / Exit", "直连 / Direct"} default button 1 cancel button 1)') || exit 0
    [[ "$answer" == "直连 / Direct" ]] || exit 0
    unset HTTP_PROXY HTTPS_PROXY ALL_PROXY http_proxy https_proxy all_proxy
    export NO_PROXY='*' no_proxy='*'
    launch_arg=--no-proxy-server
  else
    host=$(field HTTPProxy)
    port=$(field HTTPPort)
    [[ -n "$host" && "$port" =~ ^[0-9]+$ ]] || fail "Invalid HTTP proxy address"
    export http_proxy="http://$host:$port" https_proxy="http://$host:$port" no_proxy='localhost,127.0.0.1,::1'
    export HTTP_PROXY="$http_proxy" HTTPS_PROXY="$https_proxy" NO_PROXY="$no_proxy"
    launch_arg="--proxy-server=$http_proxy"
  fi
fi
args=()
case "$mode" in electron) args+=("$launch_arg");; env) ;; *) fail "Unknown launch mode";; esac
nohup "$exe" "${args[@]}" </dev/null >/dev/null 2>&1 &
done
