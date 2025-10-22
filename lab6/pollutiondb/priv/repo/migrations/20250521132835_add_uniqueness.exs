defmodule Pollutiondb.Repo.Migrations.AddUniqueness do
  use Ecto.Migration

  def change do
    create unique_index(:stations, [:name], name: :unique_station_names)

    create unique_index(:stations, [:lon, :lat], name: :unique_station_coords)

    create unique_index(
      :readings,
      [:station_id, :date, :time, :type],
      name: :unique_reading_per_station_datetime_type
    )
  end
end
