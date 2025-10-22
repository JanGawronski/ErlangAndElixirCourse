-module(pollution_server).

-export([start/0, stop/0, add_station/2, add_value/4, remove_value/3, get_one_value/3, get_station_min/2, get_daily_mean/2]).
-export([init/0]).

start() -> register(server, spawn(pollution_server, init, [])).

init() -> loop(pollution:create_monitor()).

stop() -> server ! stop.

add_station(Name, Location) -> 
    server ! {add_station, self(), Name, Location}, 
    receive
        Response -> Response
    end.

add_value(Station, Datetime, Type, Value) ->
    server ! {add_value, self(), Station, Datetime, Type, Value}, 
    receive
        Response -> Response
    end.

remove_value(Station, Datetime, Type) ->
    server ! {remove_value, self(), Station, Datetime, Type}, 
    receive
        Response -> Response
    end.

get_one_value(Station, Datetime, Type) ->
    server ! {get_one_value, self(), Station, Datetime, Type}, 
    receive
        Response -> Response
    end.

get_station_min(Station, Type) ->
    server ! {get_station_min, self(), Station, Type}, 
    receive
        Response -> Response
    end.

get_daily_mean(Date, Type) ->
    server ! {get_daily_mean, self(), Date, Type}, 
    receive
        Response -> Response
    end.

loop(M) ->
    receive
        {add_station, Pid, Name, Location} ->
            case pollution:add_station(Name, Location, M) of
                {error, Message} ->
                    Pid ! {error, Message},
                    loop(M);
                New_M -> 
                    Pid ! ok,
                    loop(New_M)
            end;
        {add_value, Pid, Station, Datetime, Type, Value} ->
            case pollution:add_value(Station, Datetime, Type, Value, M) of
                {error, Message} ->
                    Pid ! {error, Message},
                    loop(M);
                New_M -> 
                    Pid ! ok,
                    loop(New_M)
            end;
        {remove_value, Pid, Station, Datetime, Type} ->
            case pollution:remove_value(Station, Datetime, Type, M) of
                {error, Message} ->
                    Pid ! {error, Message},
                    loop(M);
                New_M -> 
                    Pid ! ok,
                    loop(New_M)
            end;
        {get_one_value, Pid, Station, Datetime, Type} ->
            Pid ! pollution:get_one_value(Station, Datetime, Type, M),
            loop(M);
        {get_station_min, Pid, Station, Type} ->
            Pid ! pollution:get_station_min(Station, Type, M),
            loop(M);
        {get_daily_mean, Pid, Date, Type} ->
            Pid ! pollution:get_daily_mean(Date, Type, M),
            loop(M);
        stop -> ok
    end.