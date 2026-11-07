#!/bin/zsh
# Vision Contours SOP build -> build/VisionContoursSOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/SimpleShapesSOP"
source ../common/build_plugin.sh
build_td_plugin VisionContoursSOP visioncontours-sop VisionContoursSOP.mm -- Vision CoreVideo
