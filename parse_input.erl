-module(parse_input).
-export([with/2]).

%region contants
% constant direction values
-define(UP, 72).
-define(DOWN, 9).
-define(LEFT, -1).
-define(RIGHT, 1).
%endregion

% move: handles moving the position and wrapping around the board
%region move

% leftward movement, accounts for board wrap at start of row
move(Pos, ?LEFT) -> utils:ternary(lists:member(Pos, [0, 9, 18, 27, 36, 45, 54, 63, 72]), Pos + 8, Pos + ?LEFT);
%

% rightward movement, accounts for board wrap at end of row
move(Pos, ?RIGHT) -> utils:ternary(lists:member(Pos, [8, 17, 26, 35, 44, 53, 62, 71, 80]), Pos - 8, Pos + ?RIGHT);
%

% upward and downward movement, accounts for board wrap at top and bottom of board
move(Pos, Dir) -> (Pos + Dir) rem 81.
%

%endregion

% with: takes the input characters and parses it to instructions
%region with

% EOF -> stop
with(eof, _State) -> stop;
%

% "q" -> stop
with("q" ++ _, _State) -> stop;
%

% "n" (when the game is over) -> newGame
with("n" ++ _, {_Pos, Turn, _Cells, _Board}) when Turn == "W" -> newGame;
%

% "N" -> newGame
with("N" ++ _, {_Pos, _Turn, _Cells, _Board}) -> newGame;
%

% any non-n character when the game is in a finished state -> return State
with(_, {Pos, Turn, Board, Cells}) when Turn == "W" -> {Pos, Turn, Board, Cells};
%

% ^ arrow -> change pos, keep parsing
with("\e[A" ++ Rest, {Pos, Turn, Board, Cells}) -> with(Rest, {move(Pos, ?UP), Turn, Board, Cells});
%

% v arrow -> change pos, keep parsing
with("\e[B" ++ Rest, {Pos, Turn, Board, Cells}) -> with(Rest, {move(Pos, ?DOWN), Turn, Board, Cells});
%

% > arrow -> change pos, keep parsing
with("\e[C" ++ Rest, {Pos, Turn, Board, Cells}) -> with(Rest, {move(Pos, ?RIGHT), Turn, Board, Cells});
%

% < arrow -> change pos, keep parsing
with("\e[D" ++ Rest, {Pos, Turn, Board, Cells}) -> with(Rest, {move(Pos, ?LEFT), Turn, Board, Cells});
%

% enter -> capture cell
with("\r" ++ Rest, State) -> with(Rest, capture:space(State, 0));
%

% x -> capture cell for X
with("x" ++ Rest, {Pos, _Turn, Board, Cells}) -> with(Rest, capture:space({Pos, "X", Board, Cells}, 0));
%

% o -> capture cell for O
with("o" ++ Rest, {Pos, _Turn, Board, Cells}) -> with(Rest, capture:space({Pos, "O", Board, Cells}, 0));
%

% x -> capture board for X
with("X" ++ Rest, {Pos, _Turn, Board, Cells}) -> with(Rest, capture:space({Pos, "X", Board, Cells}, 1));
%

% o -> capture board for O
with("O" ++ Rest, {Pos, _Turn, Board, Cells}) -> with(Rest, capture:space({Pos, "O", Board, Cells}, 1));
%

% any other character -> keep parsing
with([_ | T], State) -> with(T, State);
%

% no more characters -> return State
with([], State) -> State.
%

%endregion
