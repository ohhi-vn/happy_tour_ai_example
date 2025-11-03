defmodule HappyTour.TourMaker.Steps.Notification do
  use Reactor.Step

  @impl true
  def run(arguments, _context, _options) do
    data = arguments.tour_info

    # Admin notifications always succeed (internal system)
    {:ok,
     %{
       notification_id: "notif_#{:rand.uniform(10000)}",
       sent_at: DateTime.utc_now(),
       message: "New tour (#{inspect(data)})"
     }}
  end

  @impl true
  def undo(result, _arguments, _context, _options) do
    IO.puts("🔔 Canceling admin notification #{result.notification_id}")
    :ok
  end
end
