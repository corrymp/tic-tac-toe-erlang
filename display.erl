-module(display).
-export([
    board/0,
    board_marker/2,
    cell_marker/2,
    selection_marker/1,
    unselection_marker/1,
    info/1,
    init/0,
    teardown/0,
    victor/1
]).

%region constants

% player symbol parts
-define(X_TOP, "╲╳╱").
-define(X_BOT, "╱╳╲").
-define(O_TOP, "╔═╗").
-define(O_BOT, "╚═╝").
-define(RESET, "\b\b\b\b\b\b\b\b\b\n").
-define(VICTOR_RESET, "\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\b\n").

% board size values
-define(CELL_WIDTH, 6).
-define(CELL_HEIGHT, 3).
-define(BOARD_MARGIN_Y, 10).
-define(BOARD_MARGIN_X, 10).
%endregion

% enable alt screen buffer hide cursor
init() ->
    % enable alt buffer
    io:put_chars("\e[?1049h"),
    % hide cursor
    io:put_chars("\e[?25l").
%

% restore cursor and end alt screen buffer
teardown() ->
    % restore cursor
    io:put_chars("\e[?25h"),
    % disable alt buffer
    io:put_chars("\e[?1049l").
%

% prints the initial board state with all the text and notation baked in
board() ->
    % move the cursor to the top left corner and move down 5 units
    io:put_chars("\e[5;0H"),
    % draw the entire board
    io:put_chars([
        "              ┌┈┈┈┈┈┐           ┌┈┈┈┈┈┐           ┌┈┈┈┈┈┐                                            \r\n",
        "              ┊  A  ┊           ┊  B  ┊           ┊  C  ┊                                            \r\n",
        "        ┌┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┬┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┬┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┐                                      \r\n",
        "        ╽  a  ┊  b  ┊  c  ╽  a  ┊  b  ┊  c  ╽  a  ┊  b  ┊  c  ╽                                      \r\n",
        "    ┌┈┈╼╬═════╪═════╪═════╬═════╪═════╪═════╬═════╪═════╪═════╬╾┈┈┐                                  \r\n",
        "    ┊ 1 ║     │     │     ║     │     │     ║     │     │     ║ 1 ┊                                  \r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊                                  \r\n",
        "┌┈┈┈┼┈┈┈╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫┈┈┈┼┈┈┈┐                              \r\n",
        "┊ 1 ┊ 2 ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║ 2 ┊ 1 ┊                              \r\n",
        "┊   ┊   ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║   ┊   ┊                              \r\n",
        "└┈┈┈┼┈┈┈╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫┈┈┈┼┈┈┈┘ ╔═══════════════════════════╗\r\n",
        "    ┊ 3 ║     │     │     ║     │     │     ║     │     │     ║ 3 ┊     ║ Press Enter to make move  ║\r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊     ║                           ║\r\n",
        "    ├┈┈╼╬═════╪═════╪═════╬═════╪═════╪═════╬═════╪═════╪═════╬╾┈┈┤     ║     Current turn: X       ║\r\n",
        "    ┊ 1 ║     │     │     ║     │     │     ║     │     │     ║ 1 ┊     ║                           ║\r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊     ║     Current board: Any    ║\r\n",
        "┌┈┈┈┼┈┈┈╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫┈┈┈┼┈┈┈┐ ║                           ║\r\n",
        "┊ 2 ┊ 2 ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║ 2 ┊ 2 ┊ ║     Current cell: Any     ║\r\n",
        "┊   ┊   ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║   ┊   ┊ ╚═══════════════════════════╝\r\n",
        "└┈┈┈┼┈┈┈╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫┈┈┈┼┈┈┈┘                              \r\n",
        "    ┊ 3 ║     │     │     ║     │     │     ║     │     │     ║ 3 ┊                                  \r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊                                  \r\n",
        "    ├┈┈╼╬═════╪═════╪═════╬═════╪═════╪═════╬═════╪═════╪═════╬╾┈┈┤                                  \r\n",
        "    ┊ 1 ║     │     │     ║     │     │     ║     │     │     ║ 1 ┊                                  \r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊                                  \r\n",
        "┌┈┈┈┼┈┈┈╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫─────╆━━━━━╅─────╫┈┈┈┼┈┈┈┐                              \r\n",
        "┊ 3 ┊ 2 ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║ 2 ┊ 3 ┊                              \r\n",
        "┊   ┊   ║     ┃     ┃     ║     ┃     ┃     ║     ┃     ┃     ║   ┊   ┊                              \r\n",
        "└┈┈┈┼┈┈┈╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫─────╄━━━━━╃─────╫┈┈┈┼┈┈┈┘                              \r\n",
        "    ┊ 3 ║     │     │     ║     │     │     ║     │     │     ║ 3 ┊                                  \r\n",
        "    ┊   ║     │     │     ║     │     │     ║     │     │     ║   ┊                                  \r\n",
        "    └┈┈╼╬═════╪═════╪═════╬═════╪═════╪═════╬═════╪═════╪═════╬╾┈┈┘                                  \r\n",
        "        ╿  a  ┊  b  ┊  c  ╿  a  ┊  b  ┊  c  ╿  a  ┊  b  ┊  c  ╿                                      \r\n",
        "        └┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┴┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┴┈┈┈┈┈┼┈┈┈┈┈┼┈┈┈┈┈┘                                      \r\n",
        "              ┊  A  ┊           ┊  B  ┊           ┊  C  ┊                                            \r\n",
        "              └┈┈┈┈┈┘           └┈┈┈┈┈┘           └┈┈┈┈┈┘                                            \r\n"
    ]).
%

% moves the cursor to the correct offset in the screen buffer
set_cursor(Pos) ->
    % Pos = <0..80>
    % board margins = 10
    % cell width = 6
    % cell height = 3
    Row = ?BOARD_MARGIN_Y + (Pos div 9) * ?CELL_HEIGHT,
    Col = ?BOARD_MARGIN_X + (Pos rem 9) * ?CELL_WIDTH,

    % moves the cursor to the coordinates (Row,Col)
    io:format("\e[~p;~pH", [Row, Col]).
%

% places the provided marker at Pos
marker(Pos, Marker) ->
    % moves the cursor to the given Pos
    set_cursor(Pos),

    % displays the passed Marker
    io:put_chars(Marker ++ "\e[42;0H").
%

%region info
% updates the info to indicate the game has been won
info({_Pos, Turn, _Board, _Cells}) when Turn == "W" ->
    info(
        % displays the winner
        io_lib:format("\e[18;78HThe winner is: ", []),

        % clears the selected board
        io_lib:format("\e[20;94H    ", []),

        % clears the selected cell
        io_lib:format("\e[22;93H    ", [])
    );
%

% draw the selection marker, board notations, and turn info
info({Pos, Turn, _Board, _Cells}) ->
    % notation for the current board
    [X, Y] = board:coordinates_from(Pos, alpha, big),

    % notation for the current cell
    [X2, Y2] = board:coordinates_from(Pos, alpha),

    % draw selection marker on current cell
    selection_marker(Pos),

    info(
        % displays current turn
        io_lib:format("\e[18;93H~s", [Turn]),

        % displays currently selected board
        io_lib:format("\e[20;94H~s, ~w", [X, Y]),

        % displays currently selected cell
        io_lib:format("\e[22;93H~s, ~w", [X2, Y2])
    ).
%

% displays the passed info and moves the cursor out of the way
info(Turn, Board, Cell) -> io:put_chars([Turn, Board, Cell, "\e[42;0H"]).
%endregion

%region selection_marker
% ensures that selection_marker is only passed a Pos value
selection_marker({Pos, _, _, _} = State) when is_tuple(State) -> selection_marker(Pos);
%

% places a selection marker at the given location
selection_marker(Pos) ->
    marker(Pos, [
        % ╮>>>╭
        "╮\e[C\e[C\e[C╭",
        % <<<<<v
        "\b\b\b\b\b\n",
        % ╯>>>╰
        "╯\e[C\e[C\e[C╰"
    ]).
%
%endregion

%region unselection_marker
% ensures that unselection_marker is only passed a Pos value
unselection_marker({Pos, _, _, _} = State) when is_tuple(State) -> unselection_marker(Pos);
%

% removes the selection marker from the given location
unselection_marker(Pos) ->
    marker(Pos, [
        % _>>>_
        " \e[C\e[C\e[C ",
        % <<<<<v
        "\b\b\b\b\b\n",
        % _>>>_
        " \e[C\e[C\e[C "
    ]).
%
%endregion

%region cell_marker
% places an X cell marker at the given Pos
cell_marker(Pos, Marker) when Marker == "X" -> cell_marker(Pos, ?X_TOP, ?X_BOT);
%

% places an O cell marker at the given Pos
cell_marker(Pos, Marker) when Marker == "O" -> cell_marker(Pos, ?O_TOP, ?O_BOT).
%

% places the past top and bottom marker pieces at the given Pos
cell_marker(Pos, Top, Bottom) ->
    marker(
        Pos,
        [
            % > (first character is part of the selection marker)
            "\e[C",

            % top part of symbol
            Top,

            % <<<v
            "\b\b\b\n",

            % bottom part of symbol
            Bottom
        ]
    ).
%
%endregion

%region victor
% displays the X victory message
victor(Turn) when Turn == "X" ->
    victor([
        "╔╤╪═════╩═════╧═════╧═════╩═════╪╤╗", ?VICTOR_RESET,
        "╣├┤                             ├┤╠", ?VICTOR_RESET,
        "║├┤ ╱╲     ╱╲   ┬──╮  ─┬─  ╭─╴  ├┤║", ?VICTOR_RESET,
        "║├┤ ╲╲╲   ╱╱╱   ├──╮   │   │╺┑  ├┤║", ?VICTOR_RESET,
        "╣├┤  ╲╲╲ ╱╱╱    ┴──╯  ─┴─  ╰─╯  ├┤╠", ?VICTOR_RESET,
        "║├┤   ╲╲╳╱╱                     ├┤║", ?VICTOR_RESET,
        "║├┤   ╱╱╳╲╲                     ├┤║", ?VICTOR_RESET,
        "╣├┤  ╱╱╱ ╲╲╲   │    │ ─┬─ │╲  │ ├┤╠", ?VICTOR_RESET,
        "║├┤ ╱╱╱   ╲╲╲  │    │  │  │ ╲ │ ├┤║", ?VICTOR_RESET,
        "║├┤ ╲╱     ╲╱   ╲╱╲╱  ─┴─ │  ╲│ ├┤║", ?VICTOR_RESET,
        "╣├┤                             ├┤╠", ?VICTOR_RESET,
        "╚╧╪═════╦═════╤═════╤═════╦═════╪╧╝"
    ]);
%

% displays the O victory message
victor(Turn) when Turn == "O" ->
    victor([
        "╔╤╪═════╩═════╧═════╧═════╩═════╪╤╗", ?VICTOR_RESET,
        "╣├┤                             ├┤╠", ?VICTOR_RESET,
        "║├┤             ┬──╮  ─┬─  ╭─╴  ├┤║", ?VICTOR_RESET,
        "║├┤ ╭───────╮   ├──╮   │   │╺┑  ├┤║", ?VICTOR_RESET,
        "╣├┤ │╔═════╗│   ┴──╯  ─┴─  ╰─╯  ├┤╠", ?VICTOR_RESET,
        "║├┤ │║     ║│                   ├┤║", ?VICTOR_RESET,
        "║├┤ │║     ║│                   ├┤║", ?VICTOR_RESET,
        "╣├┤ │╚═════╝│  │    │ ─┬─ │╲  │ ├┤╠", ?VICTOR_RESET,
        "║├┤ ╰───────╯  │    │  │  │ ╲ │ ├┤║", ?VICTOR_RESET,
        "║├┤             ╲╱╲╱  ─┴─ │  ╲│ ├┤║", ?VICTOR_RESET,
        "╣├┤                             ├┤╠", ?VICTOR_RESET,
        "╚╧╪═════╦═════╤═════╤═════╦═════╪╧╝"
    ]);
%

% displays the passed victory message at the correct location
victor(Victor) ->
    io:put_chars("\e[17;19H" ++ Victor).
%
%endregion

%region board_marker
% places a board sized X marker starting at Pos
board_marker(Pos, Marker) when Marker == "X" ->
    marker(
        Pos,
        [
            "\e[C\e[C\e[C\e[C",
            "╱╲\e[C\e[C\e[C\e[C\e[C╱╲",
            ?RESET,
            "╲ ╲\e[C\e[C\e[C╱ ╱",
            ?RESET,
            "\e[C╲ ╲━╱ ╱\e[C",
            ?RESET,
            "\e[C\e[C╲\e[C\e[C\e[C╱\e[C\e[C",
            ?RESET,
            "\e[C\e[C╱\e[C\e[C\e[C╲\e[C\e[C",
            ?RESET,
            "\e[C╱ ╱━╲ ╲\e[C",
            ?RESET,
            "╱ ╱\e[C\e[C\e[C╲ ╲",
            ?RESET,
            "╲╱\e[C\e[C\e[C\e[C\e[C╲╱"
        ]
    );
%

% places a board sized O marker starting at Pos
board_marker(Pos, Marker) when Marker == "O" ->
    marker(
        Pos,
        [
            "\n\e[C\e[C\e[C\e[C",
            "╭┴╴\e[C\e[C\e[C╶┴╮",
            ?RESET,
            "┤╔═════╗├",
            ?RESET,
            "│║\e[C\e[C\e[C\e[C\e[C║│",
            ?RESET,
            "│║\e[C\e[C\e[C\e[C\e[C║│",
            ?RESET,
            "┤╚═════╝├",
            ?RESET,
            "╰┬╴\e[C\e[C\e[C╶┬╯"
        ]
    ).
%
%endregion
