-module(utils).
-export([
    ternary/3,
    print/2,
    print/1,
    assert/2,
    log_boards/2
]).

ternary(Cond, True, False) when is_function(Cond) -> case Cond() of true -> True; false -> False end;
ternary(Cond, True, False) -> case Cond of true -> True; false -> False end.

% !![DEBUG]
print(Message, Replacements) -> output_to_log_file(io_lib:format(Message, Replacements)).

% !![DEBUG]
print(Message) -> output_to_log_file(Message).

% !![DEBUG]
output_to_log_file(Message) ->
    {ok, File} = file:open("log.txt", [append]),
    io:put_chars(File, Message++"\n"),
    file:close(File),
    ok.

assert(Cond, _Reason) when Cond == true -> ok;
assert(Cond, Reason) -> {error, Reason, Cond}.

log_boards(Board, Cells) when is_tuple(Board) -> log_boards(tuple_to_list(Board), Cells);
log_boards(Board, Cells) when is_tuple(Cells) -> log_boards(Board, tuple_to_list(Cells));
log_boards(Board, Cells) ->
    [A|[B|[C|[D|[E|[F|[G|[H|[I|_]]]]]]]]] = lists:map(fun(Space) -> case Space of "" -> "_"; _ -> Space end end, Board),

    [A1|[A2|[A3|[A4|[A5|[A6|[A7|[A8|[A9|Row2]]]]]]]]] = lists:map(fun(Cell) -> case Cell of "" -> "_"; _ -> Cell end end, Cells),
    [B1|[B2|[B3|[B4|[B5|[B6|[B7|[B8|[B9|Row3]]]]]]]]] = Row2,
    [C1|[C2|[C3|[C4|[C5|[C6|[C7|[C8|[C9|Row4]]]]]]]]] = Row3,

    [D1|[D2|[D3|[D4|[D5|[D6|[D7|[D8|[D9|Row5]]]]]]]]] = Row4,
    [E1|[E2|[E3|[E4|[E5|[E6|[E7|[E8|[E9|Row6]]]]]]]]] = Row5,
    [F1|[F2|[F3|[F4|[F5|[F6|[F7|[F8|[F9|Row7]]]]]]]]] = Row6,

    [G1|[G2|[G3|[G4|[G5|[G6|[G7|[G8|[G9|Row8]]]]]]]]] = Row7,
    [H1|[H2|[H3|[H4|[H5|[H6|[H7|[H8|[H9|Row9]]]]]]]]] = Row8,
    [I1|[I2|[I3|[I4|[I5|[I6|[I7|[I8|[I9|_]]]]]]]]] = Row9,

    Text = io_lib:format(
        "~n"++
        "       Cells          Board~n"++
        "+-----+-----+-----+  +-----+~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|  |~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|  |~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|  |~s ~s ~s|~n"++
        "+-----+-----+-----+  +-----+~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "+-----+-----+-----+~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "|~s ~s ~s|~s ~s ~s|~s ~s ~s|~n"++
        "+-----+-----+-----+~n"++
        "~n"++
        "-- Raw --~n"++
        "~w~n~n~w~n"++
        "-- Endraw --~n",
        [
            A1,B1,C1,D1,E1,F1,G1,H1,I1, A,B,C,
            A2,B2,C2,D2,E2,F2,G2,H2,I2, D,E,F,
            A3,B3,C3,D3,E3,F3,G3,H3,I3, G,H,I,
            A4,B4,C4,D4,E4,F4,G4,H4,I4,
            A5,B5,C5,D5,E5,F5,G5,H5,I5,
            A6,B6,C6,D6,E6,F6,G6,H6,I6,
            A7,B7,C7,D7,E7,F7,G7,H7,I7,
            A8,B8,C8,D8,E8,F8,G8,H8,I8,
            A9,B9,C9,D9,E9,F9,G9,H9,I9,

            Board, 
            Cells
    ]),

    output_to_log_file(Text).
