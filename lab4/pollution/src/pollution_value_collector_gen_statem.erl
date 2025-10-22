-module(pollution_value_collector_gen_statem).
-behaviour(gen_statem).

-export([start_link/0, set_station/1, add_value/3, store_data/0, stop/0]).
-export([init/1, terminate/3, station/3, value/3, callback_mode/0]).

set_station(Station) -> gen_statem:cast(?MODULE, {set_station, Station}).
add_value(Datetime, Type, Value) -> gen_statem:cast(?MODULE, {add_value, {Datetime, Type, Value}}).
store_data() -> gen_statem:cast(?MODULE, store_data).


start_link() -> gen_statem:start_link({local, ?MODULE}, ?MODULE, [], []).

init([]) -> {ok, station, nothing}.

station(_Event, {set_station, Station}, _) -> {next_state, value, {Station, []}}.

value(_Event, {add_value, Value}, {Station, Values}) -> {next_state, value, {Station, Values ++ [Value]}};

value(_Event, store_data, {Station, Values}) -> 
    [pollution_gen_server:addValue(Station, Datetime, Type, Value) || {Datetime, Type, Value} <- Values],
    {next_state, station, nothing}.

stop() -> gen_statem:stop(?MODULE).

terminate(_Reason, _State, _Data) -> ok.

callback_mode() -> state_functions.