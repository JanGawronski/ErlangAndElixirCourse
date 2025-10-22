-module(pollution).

-export([create_monitor/0, add_station/3, add_value/5, remove_value/4, get_one_value/4, get_station_min/3, get_daily_mean/3, get_daily_min/3, get_maximum_growth_time/2]).

%get_additional_task() -> "Dodaj do modułu pollution funkcję get_maximum_growth_time, która wyszuka godzinę, o której wzrost poziomu zanieczyszczeń danego typu jest największy".

-record(monitor, {measurements = #{}, name_to_location = #{}, location_to_name = #{}}).

create_monitor() -> #monitor{}.

add_station(_, {X, Y}, _) when is_number(X) == false orelse is_number(Y) == false -> {error, "Location should be tuple of two numbers"};
add_station(_, Location, _) when is_tuple(Location) == false -> {error, "Location should be tuple of two numbers"};
add_station(_, Location, _) when tuple_size(Location) /= 2 -> {error, "Location should be tuple of two numbers"};
add_station(Name, _, _) when is_list(Name) orelse is_binary(Name) == false -> {error, "Name should be string"};

add_station(Name, Location, #monitor{name_to_location = Name_to_location, location_to_name = Location_to_name} = Monitor) ->
    case {
        maps:is_key(Name, Name_to_location),
        maps:is_key(Location, Location_to_name)
    } of
        {true, true} -> 
            case maps:get(Name, Name_to_location) == Location of
                true -> {error, "Station already exists"};
                _ -> {error, "Stations with this name and location already exist"}
            end;
        {true, _} -> {error, "Station with this name already exists"};
        {_, true} -> {error, "Station with this location already exists"};
        _ ->
            New_Name_to_location = maps:put(Name, Location, Name_to_location),
            New_Location_to_name = maps:put(Location, Name, Location_to_name),
            Monitor#monitor{name_to_location = New_Name_to_location, location_to_name = New_Location_to_name}
    end.

add_value(Name, Datetime, Type, Value, #monitor{name_to_location = Name_to_location} = Monitor) when is_list(Name) orelse is_binary(Name) -> 
    case maps:is_key(Name, Name_to_location) of
        true -> add_value(maps:get(Name, Name_to_location), Datetime, Type, Value, Monitor);
        _ -> {error, "No such station"}
    end;

add_value(_, Datetime, _, _, _) when is_tuple(Datetime) == false -> {error, "Datetime should be tuple of two tuples"};
add_value(_, Datetime, _, _, _) when tuple_size(Datetime) /= 2 -> {error, "Datetime should be tuple of two tuples"};
add_value(_, {Date, Time}, _, _, _) when is_tuple(Date) == false orelse is_tuple(Time) == false -> {error, "Datetime should be tuple of two tuples"};
add_value(_, {Date, Time}, _, _, _) when tuple_size(Date) /= 3 orelse tuple_size(Time) /= 3 -> {error, "Datetime should be tuple of two tuples"};
add_value(_, _, Type, _, _) when is_list(Type) orelse is_binary(Type)  == false -> {error, "Type should be a string"};
add_value(_, _, _, Value, _) when is_number(Value) == false -> {error, "Value should be a number"};
add_value(Location, _, _, _, _) when is_tuple(Location) == false -> {error, "Location should be tuple of two numbers"};
add_value(Location, _, _, _, _) when tuple_size(Location) /= 2 -> {error, "Location should be tuple of two numbers"};
add_value({X, Y}, _, _, _, _) when is_number(X) == false orelse is_number(Y) == false -> {error, "Location should be tuple of two numbers"};

add_value(Location, Datetime, Type, Value, #monitor{measurements = Measurements, location_to_name = Location_to_name} = Monitor) ->
    case maps:is_key(Location, Location_to_name) of
        true -> 
            case maps:is_key({Location, Datetime, Type}, Measurements) of
                true -> {error, "Measurement already exists"};
                _ -> 
                    New_Measurements = maps:put({Location, Datetime, Type}, Value, Measurements),
                    Monitor#monitor{measurements = New_Measurements}
            end;
        _ -> 
            {error, "No such station"}
    end.

remove_value(Name, Datetime, Type, #monitor{name_to_location = Name_to_location} = Monitor) when is_list(Name) orelse is_binary(Name)  -> 
    case maps:is_key(Name, Name_to_location) of
        true -> remove_value(maps:get(Name, Name_to_location), Datetime, Type, Monitor);
        _ -> {error, "No such station"}
    end;

remove_value(Location, Datetime, Type, #monitor{measurements = Measurements} = Monitor) -> 
    case maps:is_key({Location, Datetime, Type}, Measurements) of
        true -> 
            New_Measurements = maps:remove({Location, Datetime, Type}, Measurements),
            Monitor#monitor{measurements = New_Measurements};
        _ -> {error, "No such measurement"}
    end.

get_one_value(Name, Datetime, Type, #monitor{name_to_location = Name_to_location} = Monitor) when is_list(Name) orelse is_binary(Name)  -> 
    case maps:is_key(Name, Name_to_location) of
        true -> get_one_value(maps:get(Name, Name_to_location), Datetime, Type, Monitor);
        _ -> {error, "No such station"}
    end;

get_one_value(Location, Datetime, Type, #monitor{measurements = Measurements}) ->
    case maps:is_key({Location, Datetime, Type}, Measurements) of
        true -> 
            maps:get({Location, Datetime, Type}, Measurements);
        _ -> {error, "No such measurement"}
    end.

get_station_min(Name, Type, #monitor{name_to_location = Name_to_location} = Monitor) when is_list(Name) orelse is_binary(Name)  -> 
    case maps:is_key(Name, Name_to_location) of
        true -> get_station_min(maps:get(Name, Name_to_location), Type, Monitor);
        _ -> {error, "No such station"}
    end;

get_station_min(Location, Type, #monitor{measurements = Measurements}) ->
    Station_measurements = maps:filter(
        fun({L, _, T}, _) when L =:= Location, T =:= Type -> true;
            (_, _) -> false
        end,
        Measurements),
    case maps:keys(Station_measurements) of
        [] -> {error, "No such measurement"};
        _ -> maps:fold(fun 
            (_, Value, nan) -> Value;
            (_, Value, Acc) -> min(Acc, Value)                
         end, 
        nan, Station_measurements)
    end.

get_daily_mean(Type, Date, #monitor{measurements = Measurements}) ->
    Daily_measurements = maps:filter(
        fun({_, {D, _}, T}, _) when D =:= Date, T =:= Type -> true;
            (_, _) -> false
        end,
        Measurements),
    case maps:keys(Daily_measurements) of
        [] -> {error, "No such measurement"};
        _ -> 
            Total = maps:fold(fun(_, Value, Acc) -> Acc + Value end, 0, Daily_measurements),
            Count = maps:size(Daily_measurements),
            Total / Count
    end.


get_daily_min(Type, Date, #monitor{measurements = Measurements}) ->
    Daily_measurements = maps:filter(
        fun({_, {D, _}, T}, _) when D =:= Date, T =:= Type -> true;
            (_, _) -> false
        end,
        Measurements),
    case maps:keys(Daily_measurements) of
        [] -> {error, "No such measurement"};
        _ -> maps:fold(fun 
            (_, Value, nan) -> Value;
            (_, Value, Acc) -> min(Acc, Value)                
         end, 
        nan, Daily_measurements)
    end.

get_maximum_growth_time(Type, #monitor{measurements = Measurements}) -> 
    Filtered_measurements = maps:filter(
        fun({_, _, T}, _) when T =:= Type -> true;
            (_, _) -> false
        end,
        Measurements),
    Station_measurements = maps:fold(
        fun(Key, Value, Acc) ->
            case Key of
                {Location, Datetime, Type} -> 
                    case maps:is_key(Location, Acc) of
                        true -> 
                            Old_measurements = maps:get(Location, Acc),
                            New_measurements = Old_measurements ++ [{Datetime, Value}],
                            maps:put(Location, New_measurements, Acc);
                        _ -> 
                            New_measurements = maps:put(Location, [{Datetime, Value}], Acc),
                            maps:put(Location, New_measurements, Acc)
                    end;
                _ -> Acc
            end
        end,
        #{},
        Filtered_measurements),
    Sorted_measurements = maps:map(
        fun(Key, Value) ->
            Sorted_value = lists:sort(fun({Datetime1, _}, {Datetime2, _}) -> Datetime1 =< Datetime2 end, Value),
            {Key, Sorted_value} 
        end,
        Station_measurements),
    Station_growth = maps:map(
        fun(Key, Value) ->
            Difference_value = lists:zipwith(
                fun({_, Value1}, {Datetime2, Value2}) -> 
                    {Datetime2, Value2 - Value1} 
                end,
                tl(Value),
                lists:sublist(Value, length(Value) - 1)),
            {Key, Difference_value}
        end,
        Sorted_measurements),
    Flat_growth = lists:flatten(maps:values(Station_growth)),
    Datetime_growth = lists:foldl(
        fun({Datetime, Growth}, Acc) ->
            case maps:is_key(Datetime, Acc) of
                true -> 
                    Old_growth = maps:get(Datetime, Acc),
                    New_growth = Old_growth + Growth,
                    maps:put(Datetime, New_growth, Acc);
                _ -> 
                    maps:put(Datetime, Growth, Acc)
            end
        end,
        #{},
        Flat_growth),
    Max_growth = maps:fold(
        fun (Datetime, Growth, nan) ->
            {Datetime, Growth};
           (Datetime, Growth, {Acc_datetime, Acc_growth}) ->
            case Growth > Acc_growth of
                true -> {Datetime, Growth};
                _ -> {Acc_datetime, Acc_growth}
            end
        end,
        nan,
        Datetime_growth),
    {_, Growth} = Max_growth,
    Growth.