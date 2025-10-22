-module(pollution_gen_server).
-behaviour(gen_server).

-export([start_link/0, addStation/2, addValue/4, getOneValue/3, removeValue/3, getStationMin/2, getDailyMin/2, getDailyMean/2, working/0, crash/0]).
-export([init/1, handle_call/3, handle_cast/2, terminate/2]).

start_link() -> gen_server:start_link({local, ?MODULE}, ?MODULE, pollution:create_monitor(), []).
init(InitialState) -> {ok, InitialState}.

addStation(Name, Location) -> gen_server:call(?MODULE, {add_station, Name, Location}).
addValue(Station, Datetime, Type, Value) -> gen_server:call(?MODULE, {add_value, Station, Datetime, Type, Value}).
removeValue(Station, Datetime, Type) -> gen_server:call(?MODULE, {remove_value, Station, Datetime, Type}).
getOneValue(Station, Datetime, Type) -> gen_server:call(?MODULE, {get_one_value, Station, Datetime, Type}).
getStationMin(Station, Type) -> gen_server:call(?MODULE, {get_station_min, Station, Type}).
getDailyMin(Date, Type) -> gen_server:call(?MODULE, {get_daily_min, Date, Type}).
getDailyMean(Date, Type) -> gen_server:call(?MODULE, {get_daily_mean, Date, Type}).
working() -> gen_server:call(?MODULE, working).
crash() -> gen_server:cast(?MODULE, crash).



handle_cast(crash, _State) -> {noreply, 1/0}.

handle_call({add_station, Name, Location}, _From, State) ->
    case pollution:add_station(Name, Location, State) of
        {error, E} -> {reply, E, State};
        NewState -> {reply, ok, NewState}
    end;

handle_call({add_value, Station, Datetime, Type, Value}, _From, State) ->
    case pollution:add_value(Station, Datetime, Type, Value, State) of
        {error, E} -> {reply, E, State};
        NewState -> {reply, ok, NewState}
    end;

handle_call({remove_value, Station, Datetime, Type}, _From, State) ->
    case pollution:remove_value(Station, Datetime, Type, State) of
        {error, E} -> {reply, E, State};
        NewState -> {reply, ok, NewState}
    end;

handle_call({get_one_value, Station, Datetime, Type}, _From, State) ->
    case pollution:get_one_value(Station, Datetime, Type, State) of
        {error, Reason} -> {reply, {error, Reason}, State};
        Value -> {reply, Value, State}
    end;

handle_call({get_station_min, Station, Type}, _From, State) ->
    case pollution:get_station_min(Station, Type, State) of
        {error, Reason} -> {reply, {error, Reason}, State};
        Value -> {reply, Value, State}
    end;

handle_call({get_daily_min, Date, Type}, _From, State) ->
    case pollution:get_daily_min(Date, Type, State) of
        {error, Reason} -> {reply, {error, Reason}, State};
        Value -> {reply, Value, State}
    end;

handle_call({get_daily_mean, Date, Type}, _From, State) ->
    case pollution:get_daily_mean(Date, Type, State) of
        {error, Reason} -> {reply, {error, Reason}, State};
        Value -> {reply, Value, State}
    end;

handle_call(working, _From, State) -> {reply, "Seems to be", State}.

terminate(_Reason, _State) -> ok.