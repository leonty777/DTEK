@echo off
echo Starting flutter clean... > build_log.txt
call flutter clean >> build_log.txt 2>&1
echo Starting flutter build apk... >> build_log.txt
call flutter build apk -v >> build_log.txt 2>&1
echo Done! >> build_log.txt
