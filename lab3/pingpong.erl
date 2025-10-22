-module(pingpong). 

-export([start/0, ping/1, pong/1, ping_loop/1, pong_loop/0]).

start() ->
    register(ping, spawn(?MODULE, ping_loop, [0])),
    register(pong, spawn(?MODULE, pong_loop, [])).

ping(N) when N > 0 -> ping ! N.

pong(N) when N > 0 -> pong ! N.

ping_loop(Acc) -> 
    receive
        0 ->
            io:format("Ping with accumulator of ~w received 0~n", [Acc]),
            ping_loop(Acc);
        N -> 
            io:format("Ping with accumulator of ~w received ~w~n", [Acc, N]),
            timer:sleep(1000),
            pong ! (N - 1),
            ping_loop(Acc + N)
    after 20000 ->
        io:format("Ping timed out~n")
    end.

pong_loop() ->
    receive
        0 ->
            io:format("Pong received 0~n"),
            pong_loop();
        N -> 
            io:format("Pong received ~p~n", [N]),
            timer:sleep(1000),
            ping ! (N - 1),
            pong_loop()
    after 20000 ->
        io:format("Pong timed out~n")
    end.