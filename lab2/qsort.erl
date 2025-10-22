-module(qsort).

-export([qs/1, random_elems/3, compare_speeds/3]).

less_than(List, Arg) -> [X || X <- List, X < Arg].

grt_eq_than(List, Arg) -> [X || X <- List, X >= Arg].

qs([]) -> [];

qs([Pivot|Rest]) -> qs(less_than(Rest, Pivot)) ++ [Pivot] ++ qs(grt_eq_than(Rest, Pivot)).

random_elems(N, Min, Max) -> [rand:uniform(Max - Min) + Min || _ <- lists:seq(1, N)].

compare_speeds(List, Fun1, Fun2) ->
    {T1, _} = timer:tc(Fun1, [List]),
    io:format("First function took ~p microseconds~n", [T1]),
    {T2, _} = timer:tc(Fun2, [List]),
    io:format("Second function took ~p microseconds~n", [T2]).

