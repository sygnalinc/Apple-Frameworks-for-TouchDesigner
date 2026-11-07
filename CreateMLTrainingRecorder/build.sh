#!/bin/zsh
# Training Recorder CHOP のビルド → build/CreateMLTrainingRecorderCHOP.plugin
cd "$(dirname "$0")"
source ../common/version.sh   # 先に SDK(TD_APP)を決める(common/td_app.sh)
export TD_SDK="$TD_APP/Contents/Resources/tfs/Samples/CPlusPlus/CHOP"
source ../common/build_plugin.sh
build_td_plugin CreateMLTrainingRecorderCHOP createmltrainingrecorder-chop CreateMLTrainingRecorderCHOP.mm --
