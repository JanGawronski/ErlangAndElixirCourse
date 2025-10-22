Code.append_path("/home/jangawronski/Documents/programming/erlang/pollution/_build/default/lib/pollution/ebin")
Application.start(:pollution)

defmodule PollutionDataLoader do
  def load(file_path) do
    File.stream!(file_path)
    |> Stream.map(&String.trim/1)
    |> Stream.map(&normalizeRow/1)
  end

  def normalizeRow(row) do
    [datetime, type, value, id, name, location] = String.split(row, ";")
    [date, time] = String.split(datetime, "T")
    %{
      datetime: {
        date |> String.split("-") |> Enum.map(&String.to_integer/1) |> List.to_tuple(),
        time |> String.split(".") |> hd() |> String.split(":") |> Enum.map(&String.to_integer/1) |> List.to_tuple()
      },
      location: location |> String.split(",") |> Enum.map(&String.to_float/1) |> List.to_tuple(),
      stationId: String.to_integer(id),
      stationName: name,
      pollutionType: type,
      pollutionLevel: String.to_float(value)
    }
  end

  def addStations(rows_stream) do
    rows_stream
    |> Stream.uniq_by(& &1.stationId)
    |> Enum.reduce(:ok, fn row, _acc ->
      :pollution_gen_server.addStation("#{row.stationId} #{row.stationName}", row.location)
    end)
  end

  def addMeasurements(rows_stream) do
    rows_stream
    |> Enum.reduce(:ok, fn row, _acc ->
      :pollution_gen_server.addValue(row.location, row.datetime, row.pollutionType, row.pollutionLevel)
    end)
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
