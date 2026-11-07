#!/bin/zsh
# Vision Flow TOP のビルド → build/VisionFlowTOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CPUMemoryTOP"
source ../common/build_plugin.sh
build_td_plugin VisionFlowTOP visionflow-top VisionFlowTOP.mm -- Vision CoreVideo
