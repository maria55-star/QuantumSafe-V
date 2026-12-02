@echo off
REM Reruleaza toate scripturile si testele si rescrie results/. Ruleaza din folderul arhivei.
cd /d "%~dp0"
if not exist build mkdir build
if not exist logs mkdir logs
if not exist results mkdir results
set RTL=build\rtl
set SRC=%RTL%\keccak_top.v %RTL%\control_path.v %RTL%\data_path.v %RTL%\transform.v %RTL%\rc.v %RTL%\state_ram.v %RTL%\stateram_inference.v

echo [1/6] Vectori din modelul de referinta (hashlib)
del /q data\vectors\v_seed* 2>nul
python src\gen_vectors.py || goto :err
if "%SEED%"=="" set SEED=2026
python src\gen_random_vectors.py --seed %SEED% --count 4 || goto :err
echo [2/6] Referinta independenta (Python pur) vs hashlib
python ref\shake_ref.py > results\ref_check.txt || goto :err
type results\ref_check.txt
echo [3/6] Teste unitare Python
python -m unittest discover -s tests -v > results\unit_tests.txt 2>&1
type results\unit_tests.txt
echo [4/6] Validarea planului de verificare
python src\validate_plan.py plan\plan_v1.vplan.jsonl > results\plan_validation.txt
type results\plan_validation.txt
echo [5/6] Corectura de portabilitate (D05) si vector players pe Icarus si Verilator
python src\patch_rtl.py || goto :err
del /q logs\player_*.log 2>nul
iverilog -g2012 -I %RTL% -o build\player_icarus.vvp tb\player.v %SRC% > logs\compile_icarus.log 2>&1
for %%F in (data\vectors\v_*.hex) do (
  if exist build\player_icarus.vvp ( vvp build\player_icarus.vvp +VEC=data/vectors/%%~nxF +NAME=%%~nF > logs\player_icarus_%%~nF.log 2>&1 ) else ( echo simulator icarus not found or compile failed > logs\player_icarus_%%~nF.log )
)
verilator --binary --timing -Wno-fatal -Wno-lint -Wno-style --top-module player -I%RTL% -Mdir build\verilator tb\player.v %SRC% > logs\compile_verilator.log 2>&1
for %%F in (data\vectors\v_*.hex) do (
  if exist build\verilator\Vplayer.exe ( build\verilator\Vplayer.exe +VEC=data/vectors/%%~nxF +NAME=%%~nF > logs\player_verilator_%%~nF.log 2>&1 ) else ( echo simulator verilator not found or compile failed > logs\player_verilator_%%~nF.log )
)
echo [6/6] Tabelul cu rezultate
python src\collect_players.py
echo GATA. Rezultatele sunt in results\
goto :eof
:err
echo EROARE la pasul de mai sus.
exit /b 1
