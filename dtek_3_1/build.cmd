@echo off
call flutter clean > build_apk_log.txt 2>&1
call flutter build apk >> build_apk_log.txt 2>&1
echo Build Complete.
