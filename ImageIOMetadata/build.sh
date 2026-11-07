#!/bin/zsh
# Image Metadata DAT のビルド → build/ImageIOMetadataDAT.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/DAT"
source ../common/build_plugin.sh
build_td_plugin ImageIOMetadataDAT imageiometadata-dat ImageIOMetadataDAT.mm -- ImageIO CoreGraphics
