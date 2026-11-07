#!/bin/zsh
# Vision Subject TOP のビルド → build/VisionSubjectTOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CPUMemoryTOP"
source ../common/build_plugin.sh
build_td_plugin VisionSubjectTOP visionsubject-top VisionSubjectTOP.mm -- Vision CoreVideo
