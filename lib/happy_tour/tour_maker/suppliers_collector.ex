defmodule HappyTour.TourMaker.SuppliersCollector do
  use Reactor

  @doc """
  ```elixir
  Reactor.run(TourMaker.SuppliersCollector,
    %{
      hotel_requirements: %{rank: 3},
      transport_requirements: %{routes: ["city"]},
      tour_guide_requirements: %{trips: ["full-day"]}
    })
  ```
  """

  input :hotel_requirements
  input :transport_requirements
  input :tour_guide_requirements

  use Namespace, TourMaker

  require Logger

  step :find_hotel, Steps.GetHotel do
    argument(:hotel_requirements, input(:hotel_requirements))
  end

  step :find_transport, Steps.GetTransport do
    argument(:transport_requirements, input(:transport_requirements))
  end

  step :find_tour_guide, Steps.GetTourGuide do
    argument(:tour_guide_requirements, input(:tour_guide_requirements))
  end

  step :out_put do
    argument :hotel_info, result(:find_hotel)
    argument :transport_info, result(:find_transport)
    argument :tour_guide_info, result(:find_tour_guide)

    run fn %{
             hotel_info: hotel_info,
             transport_info: transport_info,
             tour_guide_info: tour_guide_info
           } ->
      {:ok,
       %{hotel_info: hotel_info, transport_info: transport_info, tour_guide_info: tour_guide_info}}
    end
  end

  return :out_put
end
