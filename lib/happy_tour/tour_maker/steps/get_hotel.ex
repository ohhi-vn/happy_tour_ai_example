defmodule HappyTour.TourMaker.Steps.GetHotel do
  use Reactor.Step

  use Namespace, Suppliers

  require Logger

  # Simulate realistic email service failures based on email content
  @impl true
  def run(arguments, _context, _options) do
    hotel = arguments.hotel_requirements
    Logger.debug("Run collect hotel step (#{inspect(hotel)}")

    hotel
    |> validate_hotel()
    |> get_hotel()
  end

  @impl true
  def compensate(error, _arguments, _context, _options) do
    case error do
      # Temporary failures - retry with helpful logging
      %{type: :network_timeout} ->
        Logger.debug("Network timeout - retrying get hotel...")
        :retry

      %{type: :rate_limit} ->
        Logger.debug("Rate limited - retrying get hotel...")
        :retry

      _other ->
        :ok
    end
  end

  @impl true
  def backoff(error, _arguments, context, _step) do
    Logger.debug(
      "backoff for hotel service, retrying #{inspect(Map.get(context, :current_try, 0))}"
    )

    case error do
      %{type: :network_timeout} ->
        retry_count = Map.get(context, :current_try, 0)
        delay_ms = (:math.pow(2, retry_count) * 1000) |> round() |> min(10_000)
        Logger.debug("Network timeout - backing off for #{delay_ms}ms")
        delay_ms

      %{type: :rate_limit} ->
        delay_ms = 10_000
        Logger.debug("Rate limited - backing off for #{delay_ms}ms")
        delay_ms

      _other ->
        :now
    end
  end

  @impl true
  def undo(result, _arguments, _context, _options) do
    Logger.debug("undo get hotel #{inspect(result)} ")
    :ok
  end

  ## private functions

  defp validate_hotel(hotel = %{hotel_name: name}) when is_binary(name) do
    Logger.debug("validating get hotel #{name} ")

    if String.length(name) > 2 do
      {:ok, hotel}
    else
      if Map.has_key?(hotel, :rank) do
        if hotel.rank < 1 or hotel.rank > 5 do
          {:error, %{type: :invalid_hotel, message: "Invalid hotel rank"}}
        else
          {:ok, Map.delete(hotel, :hotel_name)}
        end
      else
        {:error, %{type: :invalid_hotel, message: "Invalid hotel information"}}
      end
    end
  end

  defp validate_hotel(hotel = %{rank: rank}) do
    if is_integer(rank) and (rank < 1 or rank > 5) do
      {:error, %{type: :invalid_hotel, message: "Invalid hotel rank"}}
    else
      {:ok, hotel}
    end
  end

  defp validate_hotel(hotel = %{location: location}) do
    if is_binary(location) and String.length(location) < 2 do
      {:error, %{type: :invalid_hotel, message: "Invalid hotel location"}}
    else
      {:ok, hotel}
    end
  end

  defp validate_hotel(_) do
    {:error, %{type: :invalid_hotel, message: "Invalid hotel information"}}
  end

  defp get_hotel({:error, _} = error) do
    error
  end

  defp get_hotel({:ok, hotel = %{hotel_name: name}}) do
    with {:ok, %{results: [hotel | _]}} <- Suppliers.search_hotels(name) do
      {:ok, hotel}
    else
      {:error, reason} ->
        Logger.error("Error searching for hotel: #{inspect(reason)}")
        {:error, %{type: :hotel_not_found, message: "Hotel not found"}}

      _ ->
        # get hotel by rank
        if Map.has_key?(hotel, :rank) do
          hotel =
            hotel
            |> Map.delete(:hotel_name)

          get_hotel({:ok, hotel})
        else
          if Map.has_key?(hotel, :location) do
            hotel =
              hotel
              |> Map.delete(:hotel_name)

            get_hotel({:ok, hotel})
          else
            {:error, %{type: :hotel_not_found, message: "Hotel not found"}}
          end
        end
    end
  end

  defp get_hotel({:ok, _hotel_params = %{rank: rank}}) do
    with {:ok, %{results: [hotel | _]}} <- Suppliers.search_hotels_by_rank(rank) do
      {:ok, hotel}
    else
      {:error, reason} ->
        Logger.error("Error searching for hotel: #{inspect(reason)}")
        {:error, %{type: :hotel_not_found, message: "Hotel not found"}}

      _ ->
        # get hotel by rank
        Logger.warning("Hotel not found by rank #{inspect(rank)}")

        {:error, %{type: :hotel_not_found, message: "Hotel not found"}}
    end
  end

  defp get_hotel({:ok, _hotel_params = %{location: location}}) do
    with {:ok, %{results: [hotel | _]}} <- Suppliers.search_hotels_by_location(location) do
      {:ok, hotel}
    else
      {:error, reason} ->
        Logger.error("Error searching for hotel: #{inspect(reason)}")
        {:error, %{type: :hotel_not_found, message: "Hotel not found"}}

      _ ->
        # get hotel by location
        Logger.warning("Hotel not found by location #{inspect(location)}")

        {:error, %{type: :hotel_not_found, message: "Hotel not found"}}
    end
  end
end
