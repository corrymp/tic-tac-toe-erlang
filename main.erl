-module(main).
-export([main/0, new_state/0]).

% returns a new State tuple <{Pos, Turn, Board, Cells}>
new_state() ->
    {
        % Pos <number>: the index of the focused cell. Should be within the range [0..80]
        % defaults to 40, the center of the board
        40,

        % Turn <string>: the symbol for the current player. Should be one of [X|O|W]
        "X",

        % Board <string[]>: each of the 9 boards that make up the full board. Each board should be one of [X|O|{empty}]
        list_to_tuple(lists:duplicate(9, "")),

        % Cells <string[]>: each of the 81 spaces. Each cell should be one of [X|O|{empty}]
        list_to_tuple(lists:duplicate(81, ""))
    }.
%

% starts the program
main() ->
    % creates an interactive shell using raw input (allowing moving the cursor around)
    ok = shell:start_interactive({noshell, raw}),

    % set up display
    display:init(),

    % draws the initial board state
    display:board(),

    % starts looping with new state
    loop(new_state()),

    % unsetup display
    display:teardown(),
    ok.
%

% heartbeat of the program
loop(State) ->
    % draw the selection marker, board notations, and turn info
    display:info(State),

    % wait for user input, then parse it
    case parse_input:with(io:get_chars("", 30), State) of
        % if the stop command is sent, end the program
        stop ->
            stop;
        newGame ->
            display:board(),
            loop(new_state());
        % if it isn't the stop command, it must be a state tuple
        NewState ->
            % unmark the prior cell
            display:unselection_marker(State),
            % and continue the loop
            loop(NewState)
    end.
%
