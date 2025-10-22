-module(calculator).

-export([number_of_readings/2, calculate_max/2, calculate_mean/2, example_data/0]).

number_of_readings([], _) -> 0;

number_of_readings([{_, {Date, _}, _} | T], Date) -> 1 + number_of_readings(T, Date);

number_of_readings([_ | T], Date) -> number_of_readings(T, Date).


contains_type([], _) -> false;

contains_type([{Type, _} | _], Type) -> true;

contains_type([_ | T], Type) -> contains_type(T, Type).


get_measurement([], _) -> {error, "No measurement found"};

get_measurement([{Type, Value} | _], Type) -> Value;

get_measurement([_ | T], Type) -> get_measurement(T, Type).


number_of_readings_with_type([], _) -> 0;

number_of_readings_with_type([{_, _, MeasureList} | T], Type) -> 
    case contains_type(MeasureList, Type) of
        true -> 1 + number_of_readings_with_type(T, Type);
        false -> number_of_readings_with_type(T, Type)
    end.


calculate_max(List, Type) -> calculate_max(List, Type, nan).

calculate_max([], _, nan) -> {error, "No readings with this type"};

calculate_max([], _, Acc) -> Acc;

calculate_max([{_, _, MeasureList} | T], Type, nan) -> 
    case contains_type(MeasureList, Type) of
        true -> calculate_max(T, Type, get_measurement(MeasureList, Type));
        false -> calculate_max(T, Type, nan)
    end;


calculate_max([{_, _, MeasureList} | T], Type, Acc) -> 
    case contains_type(MeasureList, Type) of
        true ->  calculate_max(T, Type, max(Acc, get_measurement(MeasureList, Type)));
        false -> calculate_max(T, Type, Acc)
    end.


calculate_sum(List, Type) -> 
    case number_of_readings_with_type(List, Type) of
        0 -> {error, "No readings with this type"};
        _ -> calculate_sum(List, Type, 0)
    end.

calculate_sum([], _, Acc) -> Acc;

calculate_sum([{_, _, MeasureList} | T], Type, Acc) -> 
    case contains_type(MeasureList, Type) of
        true -> calculate_sum(T, Type, Acc + get_measurement(MeasureList, Type));
        false -> calculate_sum(T, Type, Acc)
    end.


calculate_mean([], _) -> 0;

calculate_mean(Readings, Type) -> calculate_sum(Readings, Type) / number_of_readings_with_type(Readings, Type).


example_data() -> 
    [{"Station1", {{2025, 3, 15}, {0, 0, 0}}, [{"temperature", 10.0}, {"humidity", 20.0}]},
     {"Station2", {{2025, 3, 15}, {0, 0, 0}}, [{"temperature", 20.0}, {"humidity", 30.0}]},
     {"Station3", {{2025, 3, 14}, {0, 0, 0}}, [{"temperature", 30.0}, {"humidity", 40.0}]},
     {"Station4", {{2025, 3, 14}, {0, 0, 0}}, [{"temperature", 40.0}, {"PM1", 50.0}]}

     ].


