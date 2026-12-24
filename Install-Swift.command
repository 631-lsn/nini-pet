#!/bin/bash
# 小妮妮 1.1.0 · macOS 13+
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
if [[ "$(uname -s)" != Darwin || "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]]; then
  echo '需要 macOS 13 或更新版本。'; exit 1
fi
sha=1911a626d74e5854b6906c5de7a14a85b33eb5ab2bedabb14bdaf2e0c90044f5
dest="$HOME/Applications/小妮妮 Swift.app"
verify() {
  [[ "$(plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist")" == "io.github.631-lsn.ninipet.swift" ]] && codesign --verify --deep --strict "$1"
}
if [[ -e "$dest" || -L "$dest" ]]; then
  if [[ ! -L "$dest" ]] && verify "$dest"; then
    echo '已安装，正在打开小妮妮。'; open "$dest"; exit 0
  fi
  echo '目标目录中已存在同名文件，未覆盖。'; exit 1
fi
tmp="$(mktemp -d "${TMPDIR:-/tmp}/nini.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
file="Nini-Swift-Mac.zip"
echo "正在下载小妮妮 · Swift 通用版"
curl --fail --show-error --location --proto '=https' --proto-redir '=https' --retry 2 "https://github.com/631-lsn/nini-pet/releases/download/v1.1.0/$file" -o "$tmp/$file"
echo "正在核对文件…"
[[ "$(shasum -a 256 "$tmp/$file" | cut -c1-64)" == "$sha" ]] || { echo '校验失败，已停止。'; exit 1; }
ditto -x -k "$tmp/$file" "$tmp/app"
verify "$tmp/app/小妮妮 Swift.app" || { echo '应用签名检查未通过。'; exit 1; }
mkdir -p "$HOME/Applications"
mv -n "$tmp/app/小妮妮 Swift.app" "$dest"
echo '安装完成。点菜单栏小妮妮头像可以开启 Antigravity 联动。'
open "$dest"
