defmodule HappyTour.TourMaker.Steps.EstimateCost do
  use Reactor.Step

  use Namespace, Suppliers

  require Logger

  # Simulate realistic email service failures based on email content
  @impl true
  def run(arguments, _context, _options) do
    Logger.debug("Run make tour step (#{inspect(arguments)}")

    arguments
    |> validate_arguments()
    |> estimate_cost()
  end

  @impl true
  def compensate(error, _arguments, _context, _options) do
    case error do
      # Temporary failures - retry with helpful logging
      %{type: :network_timeout} ->
        IO.puts("Network timeout - retrying create tour...")
        :retry

      %{type: :rate_limit} ->
        IO.puts("Rate limited - retrying create tour...")
        :retry

      _other ->
        :ok
    end
  end

  @impl true
  def backoff(error, _arguments, context, _step) do
    Logger.debug(
      "backoff for tour maker service, retrying #{inspect(Map.get(context, :current_try, 0))}"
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
    Logger.debug("Canceling tour maker #{inspect(result)}")
    :ok
  end

  ## private functions
  #

  defp validate_arguments(arguments) when is_map(arguments) do
    Logger.debug("Validating arguments for making tour, #{inspect(arguments)}")

    if Map.has_key?(arguments, :hotel_info) and Map.has_key?(arguments, :transport_info) and
         Map.has_key?(arguments, :tour_guide_info) and Map.has_key?(arguments, :requirements) do
      {:ok, arguments}
    else
      {:error, %{type: :invalid_arguments, message: "Invalid argument for making tour"}}
    end
  end

  defp estimate_cost({:error, _} = error) do
    Logger.debug("Error calculating total cost: #{inspect(error)}")
    {:error, error}
  end

  defp estimate_cost(
         {:ok,
          %{
            hotel_info: hotel_info,
            transport_info: transport_info,
            tour_guide_info: tour_guide_info,
            requirements: requirements
          } = arguments}
       ) do
    Logger.debug("Estimating cost for tour, requirements: #{inspect(requirements)}")

    Logger.debug("Estimating cost for tour, transport_info: #{inspect(transport_info)}")

    with {:ok, hotel_cost} <-
           estimate_hotel_cost(hotel_info, requirements.hotel),
         {:ok, transport_cost} <-
           estimate_transport_cost(
             transport_info,
             requirements.transport
           ),
         {:ok, guide_cost} <-
           estimate_guide_cost(tour_guide_info, requirements.tour_guide) do
      total_cost = hotel_cost + transport_cost + guide_cost

      Logger.debug("Total cost calculated: #{total_cost}")
      {:ok, %{total_cost: total_cost, suppliers_requirements: arguments}}
    else
      failed ->
        Logger.error("Error calculating total cost: #{inspect(failed)}")
        {:error, failed}
    end
  end

  defp estimate_hotel_cost(
         hotel = %Suppliers.Hotel{hotel_rooms: hotel_rooms},
         requirement = %HappyTour.AiAgents.Types.HotelInfo{}
       )
       when is_list(hotel_rooms) do
    Logger.debug("Estimate for hotel rooms: #{inspect(hotel_rooms)}")

    case hotel_rooms do
      [] ->
        {:error, %{type: :invalid_hotel_rooms, message: "No hotel rooms available"}}

      [room | _] ->
        {:ok, room.price_per_room * requirement.nights}
    end
  end

  defp estimate_hotel_cost(_, _) do
    Logger.error("Unexpected argument")
    {:error, :unexpected_argument}
  end

  defp estimate_transport_cost(
         transport_info,
         requirement = %HappyTour.AiAgents.Types.TransportInfo{}
       )
       when is_list(transport_info) do
    Logger.debug("estimate for transport routes: #{inspect(transport_info)}")

    cost =
      transport_info
      |> Enum.reduce(0, fn route, acc ->
        Logger.debug("Route for sum: #{inspect(route)}")
        acc + route.price
      end)

    {:ok, cost}
  end

  defp estimate_transport_cost(_, _) do
    Logger.error("Unexpected argument")
    {:error, :unexpected_argument}
  end

  defp estimate_guide_cost(
         tour_guide_info = %Suppliers.TourGuide{trips: trips},
         requirement = %HappyTour.AiAgents.Types.TourGuideInfo{}
       )
       when is_list(trips) do
    Logger.debug("Estimate for tour guide info: #{inspect(tour_guide_info)}")

    case trips do
      [] ->
        {:error, %{type: :invalid_hotel_rooms, message: "No hotel rooms available"}}

      [trip | _] ->
        {:ok, trip.price * requirement.days}
    end
  end

  defp estimate_guide_cost(_, _) do
    Logger.error("Unexpected argument")
    {:error, :unexpected_argument}
  end
end
