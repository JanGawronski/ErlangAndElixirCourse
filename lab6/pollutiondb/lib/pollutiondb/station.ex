require Ecto.Query

defmodule Pollutiondb.Station do
  use Ecto.Schema

  schema "stations" do
      field :name, :string
      field :lon, :float
      field :lat, :float
      has_many :readings, Pollutiondb.Reading
  end

  @spec add(%{
          :__struct__ => atom() | %{:__changeset__ => any(), optional(any()) => any()},
          optional(atom()) => any()
        }) :: any()
  def add(station) do
    station
    |> changeset(%{})
    Pollutiondb.Repo.insert(station)
  end

  def get_all() do
    Pollutiondb.Repo.all(__MODULE__)
  end

  def get_by_id(id) do
    Pollutiondb.Repo.get(__MODULE__, id)
  end

  def remove(station) do
    Pollutiondb.Repo.delete(station)
  end

  def find_by_name(name) do
    Pollutiondb.Repo.get_by(__MODULE__, name: name)
  end

  def find_by_location(lon, lat) do
    Pollutiondb.Repo.get_by(__MODULE__, lon: lon, lat: lat)
  end

  def find_by_location_range(lon_min, lon_max, lat_min, lat_max) do
    Ecto.Query.from(s in Pollutiondb.Station,
      where: s.lon >= ^lon_min,
      where: s.lon <= ^lon_max,
      where: s.lat >= ^lat_min,
      where: s.lat <= ^lat_max)
      |> Pollutiondb.Repo.all
  end

  def update_name(station, newname) do
    station
    |> changeset(%{name: newname})
    |> Pollutiondb.Repo.update
  end

  def add(name, lon, lat) do
    %Pollutiondb.Station{}
    |> changeset(%{name: name, lon: lon, lat: lat})
    |> Pollutiondb.Repo.insert
  end

  defp changeset(station, changesmap) do
    station
    |> Ecto.Changeset.cast(changesmap, [:name, :lon, :lat])
    |> Ecto.Changeset.validate_required([:name, :lon, :lat])
    |> Ecto.Changeset.validate_number(:lon, [greater_than_or_equal_to: -180, less_than_or_equal_to: 180])
    |> Ecto.Changeset.validate_number(:lat, [greater_than_or_equal_to: -90, less_than_or_equal_to: 90])
    |> Ecto.Changeset.unique_constraint(:name)
    |> Ecto.Changeset.unique_constraint([:lon, :lat])
  end


  def example() do
    [
      %Pollutiondb.Station{name: "s1", lon: 1.1, lat: 1.1},
      %Pollutiondb.Station{name: "s2", lon: 2.1, lat: 2.1},
      %Pollutiondb.Station{name: "s3", lon: 3.1, lat: 3.1},
      %Pollutiondb.Station{name: "s4", lon: 4.1, lat: 4.1}
    ]
  end
end
