-module(sensor_dist).

-export([get_rand_locations/1, dist/2, find_for_person/2, find_closest/2, find_for_person/3, find_closest_parallel/2]).

get_rand_locations(N) -> [{rand:uniform(10000), rand:uniform(10000)} || _ <- lists:seq(1, N)].

dist({X1, Y1}, {X2, Y2}) -> math:sqrt((X2 - X1) * (X2 - X1) + (Y2 - Y1) * (Y2 - Y1)).

find_for_person(PersonLocation, SensorsLocations) -> lists:min([{dist(PersonLocation, SensorLocation), {PersonLocation, SensorLocation}} || SensorLocation <- SensorsLocations]).

find_closest(PersonsLocations, SensorsLocations) -> lists:min([find_for_person(PersonLocation, SensorsLocations) || PersonLocation <- PersonsLocations]).

find_for_person(PersonLocation, SensorsLocations, ParentPID) -> ParentPID ! find_for_person(PersonLocation, SensorsLocations).

find_closest_parallel(PersonLocations, SensorsLocations) ->
    [spawn(?MODULE, find_for_person, [PersonLocation, SensorsLocations, self()]) || PersonLocation <- PersonLocations],
    lists:min([receive Result -> Result end || _ <- PersonLocations]).

