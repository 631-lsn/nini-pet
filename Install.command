#!/bin/bash
# 小妮妮 1.0.0 · macOS 13+
set -euo pipefail
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
if [[ "$(uname -s)" != Darwin || "$(sw_vers -productVersion | cut -d. -f1)" -lt 13 ]]; then
  echo '需要 macOS 13 或更新版本。'; exit 1
fi
if [[ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" == 1 ]]; then
  arch=arm64
  sha=eeea31e54fab0c069fbfc2306e9272874569d6d9f2145cdfd49ec6f8785b9a42
else
  arch=x64
  sha=204cb296ac2c76de8ae388d92980a875e4ed85ff8280060665a29ec7f9b487c7
fi
dest="$HOME/Applications/小妮妮.app"
verify() {
  [[ "$(plutil -extract CFBundleIdentifier raw "$1/Contents/Info.plist")" == "io.github.631-lsn.ninipet" ]] && codesign --verify --deep --strict "$1"
}
if [[ -e "$dest" || -L "$dest" ]]; then
  if [[ ! -L "$dest" ]] && verify "$dest"; then
    echo '已安装，正在打开小妮妮。'; open "$dest"; exit 0
  fi
  echo '目标目录中已存在同名文件，未覆盖。'; exit 1
fi
tmp="$(mktemp -d "${TMPDIR:-/tmp}/nini.XXXXXXXX")"
trap 'rm -rf -- "$tmp"' EXIT
file="Nini-Mac-$arch.zip"
echo "正在下载小妮妮 · $arch"
curl --fail --show-error --location --proto '=https' --proto-redir '=https' --retry 2 "https://github.com/631-lsn/nini-pet/releases/download/v1.0.0/$file" -o "$tmp/$file"
echo "正在核对文件…"
[[ "$(shasum -a 256 "$tmp/$file" | cut -c1-64)" == "$sha" ]] || { echo '校验失败，已停止。'; exit 1; }
ditto -x -k "$tmp/$file" "$tmp/app"
verify "$tmp/app/小妮妮.app" || { echo '应用签名检查未通过。'; exit 1; }
mkdir -p "$HOME/Applications"
mv -n "$tmp/app/小妮妮.app" "$dest"
echo '安装完成。点菜单栏小妮妮头像可以开启 Antigravity 联动。'
open "$dest"
