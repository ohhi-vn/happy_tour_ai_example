defmodule HappyTour.TourMaker.Steps.GetTransport do
  use Reactor.Step

  use Namespace, Suppliers

  require Logger

  # Simulate realistic email service failures based on email content
  @impl true
  def run(arguments, _context, _options) do
    transport = arguments.transport_requirements

    IO.puts("Run collect transport step (#{inspect(transport)}")

    transport
    |> validate_transport()
    |> get_transport_routes()
  end

  @impl true
  def compensate(error, _arguments, _context, _options) do
    case error do
      # Temporary failures - retry with helpful logging
      %{type: :network_timeout} ->
        IO.puts("Network timeout - retrying get transport...")
        :retry

      %{type: :rate_limit} ->
        IO.puts("Rate limited - retrying get transport...")
        :retry

      _other ->
        :ok
    end
  end

  @impl true
  def backoff(error, _arguments, context, _step) do
    IO.puts(
      "backoff for transport service, retrying #{inspect(Map.get(context, :current_try, 0))}"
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
    IO.puts("Canceling get transport #{inspect(result)}")
    :ok
  end

  ## private functions

  defp validate_transport(transport_routes = %{routes: [_ | _]}) do
    {:ok, transport_routes}
  end

  defp validate_transport(transport_routes) do
    Logger.warning("Invalid transport information, #{inspect(transport_routes)}")
    {:error, %{type: :invalid_transport, message: "Invalid transport information"}}
  end

  defp get_transport_routes({:error, _} = error) do
    error
  end

  defp get_transport_routes({:ok, %{routes: routes}})
       when is_list(routes) do
    result =
      routes
      |> Enum.map(fn route_name ->
        with {:ok, result} <- Suppliers.search_transport_routes(route_name) do
          Logger.debug("Searching for transport: #{route_name}, results: #{inspect(result)}")

          case result.results do
            [route | _] ->
              {route_name, {:ok, route}}

            [] ->
              {route_name, {:error, :not_found}}
          end
        else
          reason ->
            Logger.error("Error searching for transport: #{inspect(reason)}")
            {route_name, {:error, %{type: :get_transport_failed, message: "Transport not found"}}}
        end
      end)
      |> Enum.filter(fn {_, {status, _}} -> status == :ok end)

    if length(result) == 0 do
      {:error, %{type: :get_transport_failed, message: "Transport failed/not found"}}
    else
      {:ok, Enum.map(result, fn {_, {:ok, route}} -> route end)}
    end
  end
end
