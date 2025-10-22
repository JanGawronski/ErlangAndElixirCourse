defmodule PollutiondbWeb.StationRangeLive do
  use PollutiondbWeb, :live_view

  alias Pollutiondb.Station

  def mount(_params, _session, socket) do
    socket = assign(socket, stations: Station.get_all, lon_min: -180, lon_max: 180, lat_min: -90, lat_max: 90)
    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <form phx-change="update">
      Lat min
      <input type="range" min="-90" max="90" name="lat_min" value={@lat_min}/><%= @lat_min %><br/>
      Lat max
      <input type="range" min="-90" max="90" name="lat_max" value={@lat_max}/><%= @lat_max %><br/>
      Lon min
      <input type="range" min="-180" max="180" name="lon_min" value={@lon_min}/><%= @lon_min %><br/>
      Lon max
      <input type="range" min="-180" max="180" name="lon_max" value={@lon_max}/><%= @lon_max %><br/>
    </form><br>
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

  def handle_event("update", %{"lat_min" => lat_min, "lat_max" => lat_max, "lon_min" => lon_min, "lon_max" => lon_max}, socket) do
    lat_min = to_float(lat_min, -90.0)
    lat_max = to_float(lat_max, 90.0)
    lon_min = to_float(lon_min, -180.0)
    lon_max = to_float(lon_max, 180.0)
    case Station.find_by_location_range(
      lon_min,
      lon_max,
      lat_min,
      lat_max) do
      nil ->
        {:noreply, assign(socket, stations: Station.get_all, lon_min: lon_min, lon_max: lon_max, lat_min: lat_min, lat_max: lat_max)}
      stations ->
        {:noreply, assign(socket, stations: stations, lon_min: lon_min, lon_max: lon_max, lat_min: lat_min, lat_max: lat_max)}
    end

  end
end
