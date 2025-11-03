defmodule HappyTour.TourMaker.Estimator do
  use Reactor

  @doc """
  ```elixir
  Reactor.run(TourMaker.Estimator,
    %{
      hotel_info: %{rank: 3},
      transport_info: %{routes: ["city"]},
      tour_guide_info: %{trips: ["full-day"]},
      requirements: %{}

    })
  ```
  """

  input :hotel_info
  input :transport_info
  input :tour_guide_info
  input :requirements

  use Namespace, TourMaker

  require Logger

  step :estimate_cost, Steps.EstimateCost do
    argument(:hotel_info, input(:hotel_info))
    argument(:transport_info, input(:transport_info))
    argument(:tour_guide_info, input(:tour_guide_info))
    argument(:requirements, input(:requirements))
  end

  step :notify_system, Steps.Notification do
    argument :tour_info, result(:estimate_cost)
  end

  return :estimate_cost
end
