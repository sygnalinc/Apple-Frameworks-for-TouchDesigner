#!/bin/zsh
# Sound Class CHOP のビルド → build/SoundClassCHOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
TD_EXTRA_CFLAGS="-I $TD_APP/Contents/Frameworks/Python.framework/Versions/3.11/include/python3.11 -undefined dynamic_lookup"
source ../common/build_plugin.sh
build_td_plugin SoundClassCHOP soundclass-chop SoundClassCHOP.mm -- SoundAnalysis AVFAudio CoreML CoreMedia
