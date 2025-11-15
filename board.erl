-module(board).
-export([
    extract_board/2,
    get_top_left_corner/1,
    get_local_index/1,
    coordinates_from/1,
    coordinates_from/2,
    coordinates_from/3,
    listify/1
]).

%region listify

% takes a board tuple and reformats it as a list of lists
listify(Board) when is_tuple(Board) -> listify(tuple_to_list(Board));
%

% takes a board list and splits it into a matrix
listify(Board) ->
    % break the board into seperate cells
    [C1 | [C2 | [C3 | [C4 | [C5 | [C6 | [C7 | [C8 | [C9 | _]]]]]]]]] = Board,
    % return a matrix with those cells
    [
        [C1, C2, C3],
        [C4, C5, C6],
        [C7, C8, C9]
    ].
%

%endregion

% gets the cells of a specific subboard by index
%region extract_board

% converts board tuple to a list for extracting
extract_board(Board, Index) when is_tuple(Board) -> extract_board(tuple_to_list(Board), Index);
%

% takes the metaboard as a list and returns the cells comprising a specified subboard
extract_board(Board, Index) when length(Board) > 9 ->
    [A1 | [A2 | [A3 | [B1 | [B2 | [B3 | [C1 | [C2 | [C3 | Row2]]]]]]]]] = Board,
    [A4 | [A5 | [A6 | [B4 | [B5 | [B6 | [C4 | [C5 | [C6 | Row3]]]]]]]]] = Row2,
    [A7 | [A8 | [A9 | [B7 | [B8 | [B9 | [C7 | [C8 | [C9 | Rows]]]]]]]]] = Row3,
    case Index of
        0 -> [[A1, A2, A3], [A4, A5, A6], [A7, A8, A9]];
        1 -> [[B1, B2, B3], [B4, B5, B6], [B7, B8, B9]];
        2 -> [[C1, C2, C3], [C4, C5, C6], [C7, C8, C9]];
        _ -> extract_board(Rows, Index - 3)
    end;
%

% takes the main board and converts it to a list
extract_board(Board, _) ->
    listify(Board).
%

%endregion

% converts the position index to the top-left cell of a board
%region get_top_left_corner

% (n % 9) - (n % 3) + (n - (n % 27)) -> 0,3,6,27,30,33,54,57,60
get_top_left_corner(Pos) when Pos < 27 -> Pos rem 9 - Pos rem 3 + 0;
get_top_left_corner(Pos) when Pos < 54 -> Pos rem 9 - Pos rem 3 + 27;
get_top_left_corner(Pos) when Pos < 81 -> Pos rem 9 - Pos rem 3 + 54.

%endregion

% converts the position index to a local board coordinate
% 3 * floor(n / 27) + floor(n % 9 / 3) -> 0,1,2,3,4,5,6,7,8
get_local_index(Pos) -> 3 * (Pos div 27) + (Pos rem 9 div 3).

%region coordinates_from

% returns the local XY coords of the currently selected cell
% X = Pos % 3, Y = floor(Pos / 3) % 3 -> (0,0), (0,1), (0,2), (1,0)...(2,1), (2,2)
coordinates_from(Pos) ->
    [
        Pos rem 3,
        (Pos div 9) rem 3
    ].
%

% returns the XY coords of the currently active board
% X = floor(Pos / 3) % 3, Y = floor(Pos / 27) % 3 -> (0,0), (0,0), (0,0), (1,0)...(1,2), (2,2)
coordinates_from(Pos, big) ->
    [
        (Pos div 3) rem 3,
        (Pos div 27) rem 3
    ];
%

% returns the local notation coords of the currently selected cell
coordinates_from(Pos, alpha) ->
    % gets the normal cell coordinates
    [X, Y] = coordinates_from(Pos),
    [
        % converts the X coord to a letter
        case X of
            0 -> "a";
            1 -> "b";
            2 -> "c"
        end,
        % adds 1 to the Y coord
        Y + 1
    ];
%

% returns the lobal coordinates of the currently selected cell
% X = Pos % 9, Y = floor(Pos / 9) -> (0,0), (1,0), (2,0), (3,0)...(7,8), (8,8)
coordinates_from(Pos, global) ->
    [
        Pos rem 9,
        Pos div 9
    ].
%

% returns the notation coords of the currently active board
coordinates_from(Pos, alpha, big) ->
    % gets the normal board coordinates
    [X, Y] = coordinates_from(Pos, big),
    [
        % converts the X coord to a letter
        case X of
            0 -> "A";
            1 -> "B";
            2 -> "C"
        end,
        % adds 1 to the Y coord
        Y + 1
    ];
%

% returns the global notation coords of the currently selected cell
coordinates_from(Pos, alpha, global) ->
    [X, Y] = coordinates_from(Pos, global),
    [
        % converts X to a letter
        case X of
            0 -> "A";
            1 -> "A";
            2 -> "A";
            3 -> "A";
            4 -> "A";
            5 -> "A";
            6 -> "A";
            7 -> "A";
            8 -> "A"
        end,
        % adds 1 to the Y coord
        Y + 1
    ].

%endregion
