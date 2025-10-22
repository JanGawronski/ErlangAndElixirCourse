-module(myLists).

-export([contains/2, duplicateElements/1, sumFloats/1]).

contains([], _) -> false;

contains([H | _], H) -> true;

contains([_ | T], X) -> contains(T, X).



duplicateElements([]) -> [];

duplicateElements([H | T]) -> [H, H | duplicateElements(T)].



sumFloats(List) -> sumFloats(List, 0.0).

sumFloats([], Acc) -> Acc;

sumFloats([H | T], Acc) when is_float(H) -> sumFloats(T, Acc + H);

sumFloats([_ | T], Acc) -> sumFloats(T, Acc).