defmodule PollutiondbWeb.ReadingLive do
  use PollutiondbWeb, :live_view

  alias Pollutiondb.Station
  alias Pollutiondb.Reading

  @spec mount(any(), any(), any()) :: {:ok, any()}
  def mount(_params, _session, socket) do
    socket = assign(socket, stations: Station.get_all, station_id: 1, type: "PM10", value: 15.0, readings: Reading.find_by_date(Date.utc_today), date: Date.utc_today)
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <form phx-submit="add">
      Add reading to station <br>
      <select name="station_id">
        <%= for station <- @stations do %>
          <option label={station.name} value={station.id} selected={station.id == @station_id}/>
        <% end %>
      </select><br>
      Type: <input type="text" name="type" value={@type} placeholder="Type" /><br>
      Value: <input type="text" name="value" value={@value} placeholder="Value" /><br>
      <button type="submit">Add reading</button>
    </form><br>

    Show readings for <br>
    <form phx-change="search">
      <input type="date" name="date" value={@date} />
    </form>
    <table>
      <tr>
        <th>Date</th><th>Time</th><th>Type</th><th>Value</th><th>Name</th><th>Longitude</th><th>Latitude</th>
      </tr>
      <%= for reading <- Enum.take(@readings, 10) do %>
        <tr>
          <td><%= reading.date %></td>
          <td><%= reading.time %></td>
          <td><%= reading.type %></td>
          <td><%= reading.value %></td>
          <td><%= reading.station.name %></td>
          <td><%= reading.station.lon %></td>
          <td><%= reading.station.lat %></td>
        </tr>
      <% end %>
    </table>
    """
  end

  defp to_float(value, default) do
    case Float.parse(value) do
      {float_value, _} -> float_value
      :error -> default
    end
  end

  defp to_date(value) do
    case Date.from_iso8601(value) do
      {:ok, date} -> date
      _ -> Date.utc_today
    end
  end

  @spec handle_event(<<_::24, _::_*24>>, map(), any()) :: {:noreply, any()}
  def handle_event("search", %{"date" => date}, socket) do
    case date do
      "" -> {:noreply, assign(socket, readings: Reading.get_latest, date: Date.utc_today)}
      _ ->
        date = to_date(date)
        {:noreply, assign(socket, readings: Reading.find_by_date(date), date: date)}
    end
  end

  def handle_event("add", %{"station_id" => station_id, "type" => type, "value" => value}, socket) do
    Reading.add(%Station{id: String.to_integer(station_id)}, type, to_float(value, 0.0))
    socket = assign(socket, readings: Reading.find_by_date(Date.utc_today), station_id: String.to_integer(station_id), type: type, value: 15.0)
    {:noreply, socket}
  end

end
