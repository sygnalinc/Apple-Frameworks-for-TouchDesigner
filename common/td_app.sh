#!/bin/zsh
# ビルドに使う TouchDesigner(= C++ SDK ヘッダの出どころ)を決めて、そのパスを stdout に出す。
# common/version.sh と tools/release.sh から呼ばれる。手で直接呼んでもよい: common/td_app.sh
#
# **対象とする最も古い TD の SDK でビルドする。** TD は自分より古い common のプラグインを読めるが、
# 新しい common は "provides an invalid opType name" という無関係に見えるエラーで拒否する
# (実測: TD 33230 は common=1/2/3 を全部読む。33070 は common=3 を読めない。SETUP.md の互換表)。
# なので「このマシンで一番新しい TD」ではなく「対象の common を持つ TD」を選ぶ。
#
#   2026-10-20 決定 / 2026-11-08 維持: TouchDesigner 2025.33070 以降を対象 = common=2
#
# 選び方:
#   - TD_APP が指定されていればそれを使う。ただし common が対象と違えば止める
#     (わざと別の SDK で試すときは TD_ALLOW_OTHER_COMMON=1 を付ける)
#   - 未指定なら /Applications/TouchDesigner*.app から common が一致するものを探し、
#     複数あれば**ビルド番号が一番小さいもの**(同じ common でも family の版が上がると
#     古い TD に拒否されうるので、保守的な方を取る)
#   - 見つからなければ入手先を出して止める(黙って新しい SDK に落ちない)
TD_TARGET_COMMON=2
TD_TARGET_BUILD=2025.33070

_common_of() {
    grep -m1 'OP_CommonAPIVersion = ' "$1/Contents/Resources/tfs/Samples/CPlusPlus/CHOP/CPlusPlus_Common.h" 2>/dev/null \
        | sed 's/[^0-9]*\([0-9]*\).*/\1/'
}
_build_of() {
    /usr/libexec/PlistBuddy -c "Print :CFBundleVersion" "$1/Contents/Info.plist" 2>/dev/null
}

if [ -n "${TD_APP:-}" ]; then
    c="$(_common_of "$TD_APP")"
    if [ -z "$c" ]; then
        echo "ERROR: TD_APP=$TD_APP に C++ SDK ヘッダが無い" >&2
        exit 1
    fi
    if [ "$c" != "$TD_TARGET_COMMON" ] && [ -z "${TD_ALLOW_OTHER_COMMON:-}" ]; then
        echo "ERROR: TD_APP=$TD_APP ($(_build_of "$TD_APP")) の SDK は common=$c。" >&2
        echo "  このリポジトリの対象は TouchDesigner $TD_TARGET_BUILD 以降(common=$TD_TARGET_COMMON)。" >&2
        echo "  common=$c でビルドすると、それより古い TD では全プラグインが読めなくなる。" >&2
        echo "  わざとそうするなら TD_ALLOW_OTHER_COMMON=1 を付ける" >&2
        exit 1
    fi
    echo "$TD_APP"
    exit 0
fi

best=""; bestnum=999999999
for a in /Applications/TouchDesigner*.app(N); do
    [ "$(_common_of "$a")" = "$TD_TARGET_COMMON" ] || continue
    n="$(_build_of "$a" | sed 's/.*\.//')"
    [ -n "$n" ] || continue
    if [ "$n" -lt "$bestnum" ]; then best="$a"; bestnum="$n"; fi
done

if [ -z "$best" ]; then
    echo "ERROR: common=$TD_TARGET_COMMON の SDK を持つ TouchDesigner が /Applications に無い。" >&2
    echo "  入っているもの:" >&2
    for a in /Applications/TouchDesigner*.app(N); do
        echo "    $a  $(_build_of "$a")  common=$(_common_of "$a")" >&2
    done
    echo "  TouchDesigner $TD_TARGET_BUILD を別名で並べて置くこと(既存の TD は上書きしない):" >&2
    echo "    https://download.derivative.ca/TouchDesigner.$TD_TARGET_BUILD.arm64.dmg" >&2
    echo "    → /Applications/TouchDesigner_${TD_TARGET_BUILD#*.}.app" >&2
    exit 1
fi
echo "$best"
