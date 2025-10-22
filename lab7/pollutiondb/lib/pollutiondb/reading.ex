require Ecto.Query

defmodule Pollutiondb.Reading do
  use Ecto.Schema
  schema "readings" do
    field :date, :date
    field :time, :time
    field :type, :string
    field :value, :float
    belongs_to :station, Pollutiondb.Station
  end

  def add(station, type, value) do
    add(station, Date.utc_today, Time.utc_now, type, value)
  end

  def add(station, date, time, type, value) do
    station
    |> Ecto.build_assoc(:readings)
    |> changeset(%{
          date: date,
          time: time,
          type: type,
          value: value})
    |> Pollutiondb.Repo.insert
  end

  def find_by_date(date, limit \\ 10) do
    Ecto.Query.from(r in Pollutiondb.Reading,
      order_by: [desc: r.date, desc: r.time],
      limit: ^limit,
      where: r.date == ^date)
      |> Pollutiondb.Repo.all
      |> Pollutiondb.Repo.preload(:station)
  end

  def get_latest(limit \\ 10) do
    Ecto.Query.from(r in Pollutiondb.Reading,
      order_by: [desc: r.date, desc: r.time],
      limit: ^limit)
    |> Pollutiondb.Repo.all
    |> Pollutiondb.Repo.preload(:station)
  end

  def changeset(reading, changesmap) do
    reading
    |> Ecto.Changeset.cast(changesmap, [:date, :time, :type, :value])
    |> Ecto.Changeset.unique_constraint([:station_id, :date, :time, :type])
  end

end
