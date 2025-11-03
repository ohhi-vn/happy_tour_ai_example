defmodule HappyTour.TourRoutes do
  use Ash.Domain,
    otp_app: :happy_tour,
    extensions: [AshPhoenix, AshAi]

  use Namespace, TourRoutes

  forms do
    form :create_attraction
    form :create_route
    form :create_route_attraction
  end

  tools do
    tool :list_locations, TourRoutes.Location, :search
    tool :read_location, TourRoutes.Location, :read
    tool :search_attractions_by_location, Attraction, :search
  end

  resources do
    resource Attraction do
      define :create_attraction, action: :create
      define :get_attraction_by_id, action: :read, get_by: :id
      define :update_attraction, action: :update
      define :destroy_attraction, action: :destroy

      define :search_attractions,
        action: :search,
        args: [:query],
        default_options: [
          load: []
        ]
    end

    resource Route do
      define :create_route, action: :create
      define :get_route_by_id, action: :read, get_by: :id
      define :update_route, action: :update
      define :destroy_route, action: :destroy

      define :search_routes,
        action: :search,
        args: [:query],
        default_options: [
          load: [:attractions]
        ]
    end

    resource RouteAttraction do
      define :create_route_attraction, action: :create
      define :get_route_attraction_by_id, action: :read, get_by: :id
      define :update_route_attraction, action: :update
      define :destroy_route_attraction, action: :destroy

    end

    resource Location do
      define :create_location, action: :create
      define :get_location_by_id, action: :read, get_by: :id
      define :update_location, action: :update
      define :destroy_location, action: :destroy

      define :search_locations,
        action: :search,
        args: [:query],
        default_options: [
          load: []
        ]
    end
  end

  def count_all_resources do
    location_count =
      Location
      |> Ash.read!()
      |> Enum.count()

    attraction_count =
      Attraction
      |> Ash.read!()
      |> Enum.count()

    tour_route_count =
      Route
      |> Ash.read!()
      |> Enum.count()

    %{
      location_count: location_count,
      attraction_count: attraction_count,
      tour_route_count: tour_route_count,
    }
  end
end
