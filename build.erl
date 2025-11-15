-module(build).
-export([all/0]).
all() ->
    lists:map(fun(File) -> file(File) end, [
        "build",
        "board",
        "capture",
        "check_wins_from",
        "display",
        "main",
        "parse_input",
        "utils"
    ]).

file(File) ->
    compile:file("../"++File, [
        {source, File},
        {return, true},
        {outdir, "../out"}
    ]).
