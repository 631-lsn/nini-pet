#!/bin/bash
# 小妮妮 1.2.0 · macOS 13+
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
if [[ "$(uname -s)" != Darwin || "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]]; then
  echo '需要 macOS 13 或更新版本。'; exit 1
fi
sha=e2a4254f7f22bcf57da4c0cb4ad5e7a863c1fc48da09c982d2915611eb15b6a5
dest="$HOME/Applications/小妮妮 Swift.app"
verify() {
  [[ "$(plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist")" == "io.github.631-lsn.ninipet.swift" ]] && codesign --verify --deep --strict "$1"
}
upgrade=no
if [[ -e "$dest" || -L "$dest" ]]; then
  if [[ ! -L "$dest" ]] && verify "$dest"; then
    version="$(plutil -extract CFBundleShortVersionString raw "$dest/Contents/Info.plist")"
    if [[ "$version" != 1.1.0 ]]; then
      echo "已安装 $version，保留现有版本。"; open "$dest"; exit 0
    fi
    if pgrep -x NiniSwift >/dev/null; then echo '请先从菜单栏退出旧版小妮妮 Swift，然后重新运行安装器。'; exit 1; fi
    upgrade=yes
  fi
  [[ ${upgrade:-no} == yes ]] || { echo '同名文件未覆盖'; exit 1; }
fi
tmp="$(mktemp -d "${TMPDIR:-/tmp}/nini.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
file="Nini-Swift-Mac.zip"
echo "正在下载小妮妮 · Swift 通用版"
curl --fail --show-error --location --proto '=https' --proto-redir '=https' --retry 2 "https://github.com/631-lsn/nini-pet/releases/download/v1.2.0/$file" -o "$tmp/$file"
echo "正在核对文件…"
[[ "$(shasum -a 256 "$tmp/$file" | cut -c1-64)" == "$sha" ]] || { echo '校验失败，已停止。'; exit 1; }
ditto -x -k "$tmp/$file" "$tmp/app"
verify "$tmp/app/小妮妮 Swift.app" || { echo '应用签名检查未通过。'; exit 1; }
mkdir -p "$HOME/Applications"
if [[ "$upgrade" == yes ]]; then
  backup="$(mktemp -d "$HOME/Applications/Nini-Backup.XXXXXXXX")"
  mv "$dest" "$backup/"
  echo "旧版备份在 $backup"
fi
if ! mv -n "$tmp/app/小妮妮 Swift.app" "$dest"; then
  if [[ "$upgrade" == yes && ! -e "$dest" ]]; then mv "$backup/小妮妮 Swift.app" "$dest"; fi
  exit 1
fi
echo '安装完成。右键勾选双人模式，或从菜单栏开启 Antigravity 联动。'
open "$dest"
