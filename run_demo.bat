@echo off
REM Demo: ruleaza circuitul pe un mesaj adus de recenzent.   run_demo.bat "mesajul tau"
cd /d "%~dp0"
if not exist build mkdir build
if not exist logs mkdir logs
python src\make_vector.py --text %1 || exit /b 1
if not exist build\rtl python src\patch_rtl.py
set RTL=build\rtl
iverilog -g2012 -I %RTL% -o build\player_icarus.vvp tb\player.v %RTL%\keccak_top.v %RTL%\control_path.v %RTL%\data_path.v %RTL%\transform.v %RTL%\rc.v %RTL%\state_ram.v %RTL%\stateram_inference.v 2> logs\compile_demo.log
vvp build\player_icarus.vvp +VEC=data/vectors/v_demo.hex +NAME=demo > logs\player_icarus_demo.log
type logs\player_icarus_demo.log
