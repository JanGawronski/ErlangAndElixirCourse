defmodule PollutiondbWeb.StationLive do
  use PollutiondbWeb, :live_view

  alias Pollutiondb.Station

  def mount(_params, _session, socket) do
    socket = assign(socket, stations: Station.get_all, name: "", lat: "", lon: "", query: "")
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    Create new station
    <form phx-submit="insert">
      <input type="text" name="name" placeholder="Name" value={@name} /><br/>
      <input type="number" name="lat" step="0.1" placeholder="Latitude" value={@lat} /><br/>
      <input type="number" name="lon" step="0.1" placeholder="Longitude" value={@lon} /><br/>
      <input type="submit" />
    </form><br>

    Search stations by name
    <form phx-change="search">
      <input type="text" name="query" placeholder="Query" value={@query} /><br/>
    </form>
    <table>
      <tr>
        <th>Name</th><th>Longitude</th><th>Latitude</th>
      </tr>
      <%= for station <- @stations do %>
        <tr>
          <td><%= station.name %></td>
          <td><%= station.lon %></td>
          <td><%= station.lat %></td>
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

  def handle_event("insert", %{"name" => name, "lat" => lat, "lon" => lon}, socket) do
    Station.add(%Station{name: name, lat: to_float(lat, 0.0), lon: to_float(lon, 0.0)})
    {:noreply, assign(socket, stations: Station.get_all, name: "", lat: "", lon: "")}
  end

  def handle_event("search", %{"query" => query}, socket) do
    case Station.find_by_name(query) do
      nil ->
        {:noreply, assign(socket, stations: Station.get_all, query: query)}
      station ->
        {:noreply, assign(socket, stations: [station], query: query)}
    end

  end
end
