#!/bin/zsh
# AVF Camera TOP のビルド → build/AVFCameraTOP.plugin
set -e
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
# NonCommercialLimit.h が TD 組み込み Python を使う(NC の解像度上限判定)
PYINC="$TD_APP/Contents/Frameworks/Python.framework/Versions/3.11/include/python3.11"
export TD_EXTRA_CFLAGS="-I $PYINC -undefined dynamic_lookup"
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CPUMemoryTOP"
source ../common/build_plugin.sh
build_td_plugin AVFCameraTOP avf-camera-top AVFCameraTOP.mm -- AVFoundation CoreMedia CoreVideo IOKit
