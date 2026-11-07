#!/bin/zsh
# バージョン情報の単一ソース。各 build.sh から source して使う。
#   TD_VERSION … リポジトリ直下の VERSION ファイル(例 0.9.0)= CFBundleShortVersionString
#   TD_BUILD   … git のコミット数 = CFBundleVersion(ビルド番号)
# td_stamp_all を .plugin 生成後に呼ぶと Info.plist へ焼き込み+再署名する。
# 最低対応 macOS の単一ソース。**未指定だとビルドしたマシンのOSが焼き込まれる**ので必ず固定する。
#   macOS 27 beta 機でビルドすると minos 27.0 になり、27のAPIを1行も使っていなくても
#   macOS 26 では dyld がロードを拒否する(配布物なら全ユーザーが起動できなくなる)。
#
# 実測(macOS 26.6 / Xcode 26.4):
#   MACOSX_DEPLOYMENT_TARGET は **clang++ には効くが swiftc には効かない**(26.0のままだった)。
#   swiftc は `-target $TD_SWIFT_TARGET` の明示が必須。
TD_MIN_MACOS="${TD_MIN_MACOS:-26.0}"
export MACOSX_DEPLOYMENT_TARGET="$TD_MIN_MACOS"      # clang++ 用

# 2回目以降の source は何もしない(build.sh が先に source し、build_plugin.sh がもう一度 source するため)
if [ -n "${_TD_VERSION_SH_SOURCED:-}" ]; then return 0; fi
_TD_VERSION_SH_SOURCED=1

# ビルドに使う TouchDesigner の SDK を決める(common/td_app.sh)。**既定は「このマシンで一番新しい TD」
# ではなく「対象の common を持つ TD」**。/Applications/TouchDesigner.app を既定にしていたら、TD を
# 33230 に上げた途端に全ビルドが common=3 になり 33070 で読めなくなるところだった(2026-11-08)。
# 見つからなければここで止まる(黙って別の SDK に落ちない)。どれを使ったかは毎回表示する
TD_APP="$("${${(%):-%x}:A:h}/td_app.sh")" || exit 1
export TD_APP
_td_ver="$(/usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$TD_APP/Contents/Info.plist" 2>/dev/null || echo "?")"
_td_common="$(grep -m1 'OP_CommonAPIVersion = ' "$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CHOP/CPlusPlus_Common.h" | sed 's/[^0-9]*\([0-9]*\).*/\1/')"
echo "TD SDK: $TD_APP ($_td_ver, common=$_td_common)  [common/td_app.sh が選択]"
unset _td_ver _td_common
TD_SWIFT_TARGET="arm64-apple-macos$TD_MIN_MACOS"     # swiftc 用(-target で明示すること)

# ビルドに使われる macOS SDK のバージョン(例 27.2)。macOS 27 専用コードの有効/無効をこれで決める。
# **`xcrun --show-sdk-version` は使わない。** 実測(2026-11・macOS 27.2): CommandLineTools に
# 27.2 SDK が入ると、xcode-select が Xcode.app を指していても xcrun / clang の既定 SDK は CLT 側になり、
# `--show-sdk-version` は Xcode の xcodebuild で CLT の SDK を引こうとして「cannot be located」で失敗する。
# 空文字 → 0 扱いになり、27 機なのに LLM AFM の AFM3 と CoreAI の LLM / ImageGen が
# **エラーも出さずにビルドから落ちる**。実際に clang が使う SDK の SDKSettings.plist を直接読む
td_sdk_version() {
    local p; p="$(xcrun --show-sdk-path 2>/dev/null)"
    /usr/libexec/PlistBuddy -c "Print :Version" "$p/SDKSettings.plist" 2>/dev/null \
        || xcrun --sdk macosx --show-sdk-version 2>/dev/null \
        || echo 0
}

TD_REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || echo ..)"
TD_VERSION="$(cat "$TD_REPO_ROOT/VERSION" 2>/dev/null || echo 0.0.0)"
TD_BUILD="$(git -C "$TD_REPO_ROOT" rev-list --count HEAD 2>/dev/null || echo 0)"

# $1 = .plugin へのパス。Info.plist にバージョンを書き込み、署名を作り直す
td_stamp_version() {
    local plist="$1/Contents/Info.plist"
    [ -f "$plist" ] || return 0
    /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $TD_VERSION" "$plist" >/dev/null 2>&1 \
        || /usr/libexec/PlistBuddy -c "Add :CFBundleShortVersionString string $TD_VERSION" "$plist" >/dev/null 2>&1
    /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $TD_BUILD" "$plist" >/dev/null 2>&1 \
        || /usr/libexec/PlistBuddy -c "Add :CFBundleVersion string $TD_BUILD" "$plist" >/dev/null 2>&1
    codesign --force --deep -s - "$1" >/dev/null 2>&1   # plist改変で署名が壊れるので再署名
}

# build/ 配下の全 .plugin にバージョンを焼く(1フォルダ2バンドルにも対応)
td_stamp_all() {
    local b
    for b in build/*.plugin; do
        [ -e "$b" ] && td_stamp_version "$b"
    done
    echo "stamped version $TD_VERSION (build $TD_BUILD)"
}
