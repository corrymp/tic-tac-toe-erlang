-module(capture).
-export([space/2, test/0]).

% populates empty spaces in a pased board with a given player
clear_board(Board, Player) -> lists:map(fun(Cell) -> case Cell of "" -> Player; _ -> Cell end end, Board).
%

%region space

% captures the currently selected cell if possible, then checks for wins
space({Pos, Turn, Board, Cells}, Level) when Level == 0 ->
    utils:print(io_lib:format("~ncapture level 0 (space) - Pos: ~w, Turn: ~s", [Pos, Turn])),
    
    % gets the owner of the currently selected cell
    case element(Pos + 1, Cells) of
        % if it's unowned...
        "" ->
            % capture the cell
            display:cell_marker(Pos, Turn),
            % Run common capture tasks
            run_capture(Pos, Turn, Board, setelement(Pos + 1, Cells, Turn), Level);
        % if it's anything else (I.E. owned by either player) return the original State
        _ -> {Pos, Turn, Board, Cells}
    end;
%

% captures the currently selected board if possible, then checks for game wins
space({Pos, Turn, Board, Cells}, Level) when Level == 1 ->
    utils:print(io_lib:format("~ncapture level 1 (board) - Pos: ~w, Turn: ~s", [Pos, Turn])),

    % get the board index
    LocalIndex = board:get_local_index(Pos),

    % gets the owner of the currently active board
    case element(LocalIndex + 1, Board) of
        % if it's unowned...
        "" ->
            % get the index of the selected cell
            CellIdx = board:get_top_left_corner(Pos),
            % capture the board
            display:board_marker(CellIdx, Turn),
            % update the state accordingly
            run_capture(Pos, Turn, setelement(LocalIndex + 1, Board, Turn), Cells, Level);
        %
        % if it's anything else (I.E. owned by either player), return the original State
        _ -> {Pos, Turn, Board, Cells}
    end;
%

% wins the game
space({Pos, Turn, Board, Cells}, Level) when Level == 2 ->
    utils:print(io_lib:format("~ncapture level 2 (full win) - Pos: ~w, Turn: ~s", [Pos, Turn])),

    % fills all empty boards with the victor
    FilledBoard = clear_board(tuple_to_list(Board), Turn),

    % fills all empty cells with the victor
    FilledCells = clear_board(tuple_to_list(Cells), Turn),

    % displays the victor message
    display:victor(Turn),

    % passes a new state indicating the game is over
    {Pos, "W", list_to_tuple(FilledBoard), list_to_tuple(FilledCells)}.
%

%endregion

% updates state on capture and starts win checks
% update the state and pass it for evaluate on whether or not a capture should take place
% takes the state and a count of win types, and determines if a board capture has taken place
run_capture(Pos, Turn, Board, Cells, Level) ->
    % converts position to the local cell index
    LocalPosition = board:get_local_index(Pos),

    % gets the symbol for the other player
    NextTurn = utils:ternary(Turn =:= "X", "O", "X"),

    % extracts the active board
    SubBoard = board:extract_board(utils:ternary(Level == 0, Cells, Board), LocalPosition),

    % get a list numbering potential win types
    WinsList = check_wins_from:space(SubBoard, Pos),

    % sums list to a single digit
    PotentialWins = lists:foldl(fun(N, Acc) -> N + Acc end, 0, WinsList),

    % !![DEBUG] prints debug info
    print_debug_info(WinsList, PotentialWins, Board, Cells, Pos, LocalPosition),

    case PotentialWins of
        % if it's 0, just return the State
        0 -> {Pos, NextTurn, Board, Cells};
        % if it's anything else, capture the active board
        _ -> space({Pos, Turn, Board, Cells}, Level + 1)
    end.
%

% !![DEBUG] Debug info
print_debug_info(WinsList, PotentialWins, Board, Cells, Pos, LocalPosition) ->
    [Row | [Col | [DiagR | [DiagL | _]]]] = WinsList,
    utils:print(
        io_lib:format(
            "Potential Wins from space ~w (local cell ~w): ~w (~s ~s ~s ~s)",
            [
                Pos,
                LocalPosition,
                PotentialWins,
                utils:ternary(Row == 1, "-", "_"),
                utils:ternary(Col == 1, "|", "_"),
                utils:ternary(DiagR == 1, "/", "_"),
                utils:ternary(DiagL == 1, "\\", "_")
            ]
        )
    ),
    utils:log_boards(Board, Cells).
%


test() ->
    display:board(),
    {_P0, _T0, B0, C0} = main:new_state(),

    %  0  1  2   3  4  5   6  7  8
    %  9 10 11  12 13 14  15 16 17 
    % 18 19 20  21 22 23  24 25 26
    %  X  -  -   -  -  -   -  X  -
    %  -  X  -   X  X  X   -  X  -
    %  -  -  X   -  -  -   -  X  -

    {P1, T1, B1, C1} = space({ 0, "X", B0, C0}, 0),
    {P2, T2, B2, C2} = space({10, "X", B1, C1}, 0),
    {P3, T3, B3, C3} = space({20, "X", B2, C2}, 0),

    {P4, T4, B4, C4} = space({12, "X", B3, C3}, 0),
    {P5, T5, B5, C5} = space({13, "X", B4, C4}, 0),
    {P6, T6, B6, C6} = space({14, "X", B5, C5}, 0),

    {P7, T7, B7, C7} = space({ 7, "X", B6, C6}, 0),
    {P8, T8, B8, C8} = space({16, "X", B7, C7}, 0),
    {P9, T9, B9, C9} = space({25, "X", B8, C8}, 0),

    %region Pos
    ok = utils:assert(P1 ==  0, "The position should not have changed"),
    ok = utils:assert(P2 == 10, "The position should not have changed"),
    ok = utils:assert(P3 == 20, "The position should not have changed"),
    ok = utils:assert(P4 == 12, "The position should not have changed"),
    ok = utils:assert(P5 == 13, "The position should not have changed"),
    ok = utils:assert(P6 == 14, "The position should not have changed"),
    ok = utils:assert(P7 ==  7, "The position should not have changed"),
    ok = utils:assert(P8 == 16, "The position should not have changed"),
    ok = utils:assert(P9 == 25, "The position should not have changed"),
    %endregion
    
    %region Board
    { B1_A1,B1_B1,B1_C1,B1_A2,B1_B2,B1_C2,B1_A3,B1_B3,B1_C3 } = B1,
    { B2_A1,B2_B1,B2_C1,B2_A2,B2_B2,B2_C2,B2_A3,B2_B3,B2_C3 } = B2,
    { B3_A1,B3_B1,B3_C1,B3_A2,B3_B2,B3_C2,B3_A3,B3_B3,B3_C3 } = B3,
    { B4_A1,B4_B1,B4_C1,B4_A2,B4_B2,B4_C2,B4_A3,B4_B3,B4_C3 } = B4,
    { B5_A1,B5_B1,B5_C1,B5_A2,B5_B2,B5_C2,B5_A3,B5_B3,B5_C3 } = B5,
    { B6_A1,B6_B1,B6_C1,B6_A2,B6_B2,B6_C2,B6_A3,B6_B3,B6_C3 } = B6,
    { B7_A1,B7_B1,B7_C1,B7_A2,B7_B2,B7_C2,B7_A3,B7_B3,B7_C3 } = B7,
    { B8_A1,B8_B1,B8_C1,B8_A2,B8_B2,B8_C2,B8_A3,B8_B3,B8_C3 } = B8,
    { B9_A1,B9_B1,B9_C1,B9_A2,B9_B2,B9_C2,B9_A3,B9_B3,B9_C3 } = B9,

    ok = utils:assert(B1_A1 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_B2 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B1_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B2_A1 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_B2 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B2_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B3_A1 == "X", "It should have been captured"),
    ok = utils:assert(B3_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_B2 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B3_C3 == "", "It should not have been captured yet"),
    

    ok = utils:assert(B4_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B4_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_B2 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B4_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B5_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B5_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_B2 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B5_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B6_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B6_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_B2 == "X", "It should have been captured"),
    ok = utils:assert(B6_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B6_C3 == "", "It should not have been captured yet"),
    

    ok = utils:assert(B7_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B7_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_B2 == "X", "It should still have been captured"),
    ok = utils:assert(B7_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B7_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B8_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B8_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_B2 == "X", "It should still have been captured"),
    ok = utils:assert(B8_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B8_C3 == "", "It should not have been captured yet"),
    
    ok = utils:assert(B9_A1 == "X", "It should still have been captured"),
    ok = utils:assert(B9_A2 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_A3 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_B1 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_B2 == "X", "It should still have been captured"),
    ok = utils:assert(B9_B3 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_C1 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_C2 == "", "It should not have been captured yet"),
    ok = utils:assert(B9_C3 == "X", "It should have been captured"),
    %endregion

    %region Cells
    {
        C9_00, C9_01, C9_02,   C9_03, C9_04, C9_05,   C9_06, C9_07, C9_08,
        C9_09, C9_10, C9_11,   C9_12, C9_13, C9_14,   C9_15, C9_16, C9_17,
        C9_18, C9_19, C9_20,   C9_21, C9_22, C9_23,   C9_24, C9_25, C9_26, 

        C9_27, C9_28, C9_29,   C9_30, C9_31, C9_32,   C9_33, C9_34, C9_35, 
        C9_36, C9_37, C9_38,   C9_39, C9_40, C9_41,   C9_42, C9_43, C9_44, 
        C9_45, C9_46, C9_47,   C9_48, C9_49, C9_50,   C9_51, C9_52, C9_53, 

        C9_54, C9_55, C9_56,   C9_57, C9_58, C9_59,   C9_60, C9_61, C9_62, 
        C9_63, C9_64, C9_65,   C9_66, C9_67, C9_68,   C9_69, C9_70, C9_71, 
        C9_72, C9_73, C9_74,   C9_75, C9_76, C9_77,   C9_78, C9_79, C9_80
    } = C9,

    utils:assert(C9_00 == "X", "The cell should have been captured"),
    utils:assert(C9_01 == "", "The cell should not have been captured"),
    utils:assert(C9_02 == "", "The cell should not have been captured"),

    utils:assert(C9_03 == "", "The cell should not have been captured"),
    utils:assert(C9_04 == "", "The cell should not have been captured"),
    utils:assert(C9_05 == "", "The cell should not have been captured"),

    utils:assert(C9_06 == "", "The cell should not have been captured"),
    utils:assert(C9_07 == "X", "The cell should have been captured"),
    utils:assert(C9_08 == "", "The cell should not have been captured"),


    utils:assert(C9_09 == "", "The cell should not have been captured"),
    utils:assert(C9_10 == "X", "The cell should have been captured"),
    utils:assert(C9_11 == "", "The cell should not have been captured"),

    utils:assert(C9_12 == "X", "The cell should have been captured"),
    utils:assert(C9_13 == "X", "The cell should have been captured"),
    utils:assert(C9_14 == "X", "The cell should have been captured"),

    utils:assert(C9_15 == "", "The cell should not have been captured"),
    utils:assert(C9_16 == "X", "The cell should have been captured"),
    utils:assert(C9_17 == "", "The cell should not have been captured"),


    utils:assert(C9_18 == "", "The cell should not have been captured"),
    utils:assert(C9_19 == "", "The cell should not have been captured"),
    utils:assert(C9_20 == "X", "The cell should have been captured"),

    utils:assert(C9_21 == "", "The cell should not have been captured"),
    utils:assert(C9_22 == "", "The cell should not have been captured"),
    utils:assert(C9_23 == "", "The cell should not have been captured"),

    utils:assert(C9_24 == "", "The cell should not have been captured"),
    utils:assert(C9_25 == "X", "The cell should have been captured"),
    utils:assert(C9_26 == "", "The cell should not have been captured"),


    utils:assert(C9_27 == "", "The cell should not have been captured"),
    utils:assert(C9_28 == "", "The cell should not have been captured"),
    utils:assert(C9_29 == "", "The cell should not have been captured"),

    utils:assert(C9_30 == "", "The cell should not have been captured"),
    utils:assert(C9_31 == "", "The cell should not have been captured"),
    utils:assert(C9_32 == "", "The cell should not have been captured"),

    utils:assert(C9_33 == "", "The cell should not have been captured"),
    utils:assert(C9_34 == "", "The cell should not have been captured"),
    utils:assert(C9_35 == "", "The cell should not have been captured"),


    utils:assert(C9_36 == "", "The cell should not have been captured"),
    utils:assert(C9_37 == "", "The cell should not have been captured"),
    utils:assert(C9_38 == "", "The cell should not have been captured"),

    utils:assert(C9_39 == "", "The cell should not have been captured"),
    utils:assert(C9_40 == "", "The cell should not have been captured"),
    utils:assert(C9_41 == "", "The cell should not have been captured"),

    utils:assert(C9_42 == "", "The cell should not have been captured"),
    utils:assert(C9_43 == "", "The cell should not have been captured"),
    utils:assert(C9_44 == "", "The cell should not have been captured"),


    utils:assert(C9_45 == "", "The cell should not have been captured"),
    utils:assert(C9_46 == "", "The cell should not have been captured"),
    utils:assert(C9_47 == "", "The cell should not have been captured"),

    utils:assert(C9_48 == "", "The cell should not have been captured"),
    utils:assert(C9_49 == "", "The cell should not have been captured"),
    utils:assert(C9_50 == "", "The cell should not have been captured"),

    utils:assert(C9_51 == "", "The cell should not have been captured"),
    utils:assert(C9_52 == "", "The cell should not have been captured"),
    utils:assert(C9_53 == "", "The cell should not have been captured"),


    utils:assert(C9_54 == "", "The cell should not have been captured"),
    utils:assert(C9_55 == "", "The cell should not have been captured"),
    utils:assert(C9_56 == "", "The cell should not have been captured"),

    utils:assert(C9_57 == "", "The cell should not have been captured"),
    utils:assert(C9_58 == "", "The cell should not have been captured"),
    utils:assert(C9_59 == "", "The cell should not have been captured"),

    utils:assert(C9_60 == "", "The cell should not have been captured"),
    utils:assert(C9_61 == "", "The cell should not have been captured"),
    utils:assert(C9_62 == "", "The cell should not have been captured"),


    utils:assert(C9_63 == "", "The cell should not have been captured"),
    utils:assert(C9_64 == "", "The cell should not have been captured"),
    utils:assert(C9_65 == "", "The cell should not have been captured"),

    utils:assert(C9_66 == "", "The cell should not have been captured"),
    utils:assert(C9_67 == "", "The cell should not have been captured"),
    utils:assert(C9_68 == "", "The cell should not have been captured"),

    utils:assert(C9_69 == "", "The cell should not have been captured"),
    utils:assert(C9_70 == "", "The cell should not have been captured"),
    utils:assert(C9_71 == "", "The cell should not have been captured"),

    
    utils:assert(C9_72 == "", "The cell should not have been captured"),
    utils:assert(C9_73 == "", "The cell should not have been captured"),
    utils:assert(C9_74 == "", "The cell should not have been captured"),

    utils:assert(C9_75 == "", "The cell should not have been captured"),
    utils:assert(C9_76 == "", "The cell should not have been captured"),
    utils:assert(C9_77 == "", "The cell should not have been captured"),

    utils:assert(C9_78 == "", "The cell should not have been captured"),
    utils:assert(C9_79 == "", "The cell should not have been captured"),
    utils:assert(C9_80 == "", "The cell should not have been captured"),

    %endregion

    %region Turn
    ok = utils:assert(T1 == "O", "It should be the next turn"),
    ok = utils:assert(T2 == "O", "It should be the next turn"),
    ok = utils:assert(T3 == "O", "It should be the next turn"),
    ok = utils:assert(T4 == "O", "It should be the next turn"),
    ok = utils:assert(T5 == "O", "It should be the next turn"),
    ok = utils:assert(T6 == "O", "It should be the next turn"),
    ok = utils:assert(T7 == "O", "It should be the next turn"),
    ok = utils:assert(T8 == "O", "It should be the next turn"),
    ok = utils:assert(T9 == "W", "It should be in a win state"),
    %endregion

    ok.