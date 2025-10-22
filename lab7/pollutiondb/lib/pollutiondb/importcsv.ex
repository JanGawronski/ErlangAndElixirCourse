defmodule Pollutiondb.Importcsv do
  def load(file_path) do
    file_path
    |> File.stream!
    |> Stream.map(&String.trim/1)
    |> Stream.map(&normalizeRow/1)
  end

  def normalizeRow(row) do
    [datetime, type, value, id, name, location] = row |> String.split(";")
    {:ok, datetime, _} = datetime |> DateTime.from_iso8601
    %{:datetime => {
      datetime |> DateTime.to_date,
      datetime |> DateTime.to_time,
    },
    :location => location |> String.split(",") |> Enum.map(&String.to_float/1) |> List.to_tuple,
    :stationId => id |> String.to_integer,
    :stationName => name,
    :pollutionType => type,
    :pollutionLevel => value |> String.to_float}
  end
  def addStations(rows) do
    rows
    |> Stream.uniq_by(& &1.stationId)
    |> Task.async_stream(fn row ->
      Pollutiondb.Station.add(
        "#{row.stationId} #{row.stationName}",
        elem(row.location, 0),
        elem(row.location, 1)
      )
    end)
    |> Stream.run
  end
  def addMeasurements(rows) do
    rows
    |> Task.async_stream(fn row ->
      Pollutiondb.Station.find_by_name("#{row.stationId} #{row.stationName}")
      |>
        Pollutiondb.Reading.add(
          elem(row.datetime, 0),
          elem(row.datetime, 1),
          row.pollutionType,
          row.pollutionLevel
        )
    end)
    |> Stream.run
  end
end
