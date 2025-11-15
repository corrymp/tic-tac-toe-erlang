@echo off
cd out
start "Erlang Ultimate Tic Tac Toe" /wait cmd.exe /c "mode con: cols=110 lines=50 && erl -noshell -s main main -s init stop"