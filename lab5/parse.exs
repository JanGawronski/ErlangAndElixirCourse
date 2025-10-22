Code.append_path("/home/jangawronski/Documents/programming/erlang/pollution/_build/default/lib/pollution/ebin")
Application.start(:pollution)

defmodule PollutionDataLoader do
  def load(file_path) do
    file_path |>
    File.read! |>
    String.split("\n") |>
    Enum.map(&normalizeRow/1)
  end
  def normalizeRow(row) do
    [datetime, type, value, id, name, location] = row |> String.split(";")
    [date, time] = datetime |> String.split("T")
    %{:datetime => {
      date |> String.split("-") |> Enum.map(&String.to_integer/1) |> List.to_tuple,
      time |> String.split(".") |> hd |> String.split(":") |> Enum.map(&String.to_integer/1) |> List.to_tuple},
    :location => location |> String.split(",") |> Enum.map(&String.to_float/1) |> List.to_tuple,
    :stationId => id |> String.to_integer,
    :stationName => name,
    :pollutionType => type,
    :pollutionLevel => value |> String.to_float}
  end
  def addStations(rows) do
    rows |>
    Enum.uniq_by(& &1.stationId) |>
    Enum.each(& :pollution_gen_server.addStation("#{&1.stationId} #{&1.stationName}", &1.location))
  end
  def addMeasurements(rows) do
    rows |>
    Enum.each(& :pollution_gen_server.addValue(&1.location, &1.datetime, &1.pollutionType, &1.pollutionLevel))
  end
end

fn ->
  rows = PollutionDataLoader.load("data.csv")
  PollutionDataLoader.addStations(rows)
  PollutionDataLoader.addMeasurements(rows)
end |>
:timer.tc |>
elem(0) |>
IO.puts
