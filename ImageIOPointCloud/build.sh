#!/bin/zsh
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/SimpleShapesSOP"
source ../common/build_plugin.sh
build_td_plugin ImageIOPointCloudSOP imageiopointcloud-sop ImageIOPointCloudSOP.mm -- ImageIO AVFoundation CoreVideo Accelerate CoreGraphics CoreMedia
