#!/bin/zsh
# CoreML TOP のビルド → build/CoreMLTOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CPUMemoryTOP"
# NC の解像度上限判定（common/NonCommercialLimit.h が licenses.isNonCommercial を引く）
PYINC="$TD_APP/Contents/Frameworks/Python.framework/Versions/3.11/include/python3.11"
export TD_EXTRA_CFLAGS="-I $PYINC -undefined dynamic_lookup"
source ../common/build_plugin.sh
build_td_plugin CoreMLTOP coreml-top CoreMLTOP.mm -- CoreML Vision CoreVideo
