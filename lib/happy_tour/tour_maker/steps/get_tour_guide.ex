defmodule HappyTour.TourMaker.Steps.GetTourGuide do
  use Reactor.Step

  use Namespace, Suppliers

  require Logger

  # Simulate realistic email service failures based on email content
  @impl true
  def run(arguments, _context, _options) do
    tour_guide = arguments.tour_guide_requirements

    Logger.debug("Run collect tour guide step (#{inspect(tour_guide)}")

    tour_guide
    |> validate()
    |> get_tour_guide()
  end

  @impl true
  def compensate(error, _arguments, _context, _options) do
    case error do
      # Temporary failures - retry with helpful logging
      %{type: :network_timeout} ->
        IO.puts("Network timeout - retrying get tour guide...")
        :retry

      %{type: :rate_limit} ->
        IO.puts("Rate limited - retrying get tour guide...")
        :retry

      _other ->
        :ok
    end
  end

  @impl true
  def backoff(error, _arguments, context, _step) do
    IO.puts(
      "backoff for tour guide service, retrying #{inspect(Map.get(context, :current_try, 0))}"
    )

    case error do
      %{type: :network_timeout} ->
        retry_count = Map.get(context, :current_try, 0)
        delay_ms = (:math.pow(2, retry_count) * 1000) |> round() |> min(10_000)
        IO.puts("Network timeout - backing off for #{delay_ms}ms")
        delay_ms

      %{type: :rate_limit} ->
        delay_ms = 10_000
        IO.puts("Rate limited - backing off for #{delay_ms}ms")
        delay_ms

      _other ->
        :now
    end
  end

  @impl true
  def undo(result, _arguments, _context, _options) do
    IO.puts("Canceling get tour guide #{inspect(result)}")
    :ok
  end

  ## private functions

  defp validate(tour_guide = %{location: location}) when is_binary(location) do
    {:ok, tour_guide}
  end

  defp validate(tour_guide = %{trips: [_ | _]}) do
    {:ok, tour_guide}
  end

  defp validate(tour_guide) do
    Logger.warning("Invalid tour guide information, #{inspect(tour_guide)}")
    {:error, %{type: :invalid_tour_guide, message: "Invalid tour guide information"}}
  end

  defp get_tour_guide({:error, _} = error) do
    error
  end

  defp get_tour_guide({:ok, %{location: location}}) do
    with {:ok, result} <- Suppliers.search_tour_guides_by_location(location) do
      Logger.debug("Searching for tour guide: #{location}, results: #{inspect(result)}")

      case result.results do
        [tour_guide | _] ->
          {:ok, tour_guide}

        [] ->
          {:error, :not_found}
      end
    else
      reason ->
        Logger.error("Error searching for tour guide: #{inspect(reason)}")
        {:error, %{type: :get_tour_guide_failed, message: "tour guide not found"}}
    end
  end

  defp get_tour_guide({:ok, %{trips: trips}})
       when is_list(trips) do
    result =
      trips
      |> Enum.map(fn trip ->
        with {:ok, result} <- Suppliers.search_tour_guides_by_trip(trip) do
          Logger.debug("Searching for tour guide: #{trip}, results: #{inspect(result)}")

          case result.results do
            [route | _] ->
              {trip, {:ok, route}}

            [] ->
              {trip, {:error, :not_found}}
          end
        else
          reason ->
            Logger.error("Error searching for tour guide: #{inspect(reason)}")
            {trip, {:error, %{type: :get_tour_guide_failed, message: "tour guide not found"}}}
        end
      end)

    if Enum.any?(result, fn {_, {status, _}} -> status == :error end) do
      {:error, %{type: :get_tour_guide_failed, message: "tour guide failed/not found"}}
    else
      {:ok, Enum.map(result, fn {_, {:ok, route}} -> route end)}
    end
  end
end
