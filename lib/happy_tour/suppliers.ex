defmodule HappyTour.Suppliers do
  use Ash.Domain, otp_app: :happy_tour, extensions: [AshPhoenix, AshAi]

  use Namespace, Suppliers

  require Ash.Query

  forms do
    form :create_hotel
    form :create_transport
    form :create_tour_guide
    form :create_restaurant
  end

  tools do
    tool :suppliers_search_hotels, Hotel, :search
    tool :suppliers_search_hotels_by_location, Hotel, :search_by_location
    tool :suppliers_search_hotels_by_rank, Hotel, :search_by_rank
    tool :suppliers_get_hotel, Hotel, :read

    tool :suppliers_search_transports, Transport, :search
    tool :suppliers_search_transports_by_location, Transport, :search_by_location
    tool :suppliers_get_transport, Transport, :read

    tool :suppliers_search_transport_routes, TransportRoute, :search_routes
    tool :suppliers_get_transport_route, TransportRoute, :read

    tool :suppliers_search_tour_guides, TourGuide, :search
    tool :suppliers_search_tour_guides_by_location, TourGuide, :search_by_location
    tool :suppliers_search_tour_trip, TourGuideTrip, :search
    tool :suppliers_get_tour_guide, TourGuide, :read

    tool :suppliers_search_restaurants, Restaurant, :search
    tool :suppliers_get_restaurant, Restaurant, :read
    tool :suppliers_search_restaurants_by_location, Restaurant, :search_by_location
  end

  resources do
    resource Hotel do
      define :create_hotel, action: :create
      define :get_hotel_by_id, action: :read, get_by: :id
      define :update_hotel, action: :update

      define :search_hotels,
        action: :search,
        args: [:query],
        default_options: [
          load: [
            :hotel_rooms,
            :total_rooms
          ]
        ]

      define :search_hotels_by_location,
        action: :search_by_location,
        args: [:query],
        default_options: [
          load: [
            :hotel_rooms,
            :total_rooms
          ]
        ]

      define :search_hotels_by_rank,
        action: :search_by_rank,
        args: [:query],
        default_options: [
          load: [
            :hotel_rooms,
            :total_rooms
          ]
        ]

      define :destroy_hotel, action: :destroy
    end

    resource HotelRoom

    resource Transport do
      define :create_transport, action: :create

      define :search_transports,
        action: :search,
        args: [:query],
        default_options: [
          load: [
            :transport_routes
          ]
        ]

      define :search_transports_by_location,
        action: :search_by_location,
        args: [:query],
        default_options: [
          load: [
            :transport_routes
          ]
        ]

      define :get_transport_by_id, action: :read, get_by: :id
      define :update_transport, action: :update

      define :destroy_transport, action: :destroy
    end

    resource TransportRoute do
      define :search_transport_routes,
        action: :search_routes,
        args: [:query],
        default_options: [
          load: [
            :transport
          ]
        ]
    end

    resource TourGuide do
      define :create_tour_guide, action: :create

      define :search_tour_guides,
        action: :search,
        args: [:query],
        default_options: [
          load: [:trips]
        ]

      define :search_tour_guides_by_location,
        action: :search_by_location,
        args: [:query],
        default_options: [
          load: [:trips]
        ]

      define :get_tour_guide_by_id, action: :read, get_by: :id
      define :update_tour_guide, action: :update

      define :destroy_tour_guide, action: :destroy
    end

    resource TourGuideTrip do
      define :create_tour_guide_trip, action: :create

      define :search_tour_trips,
        action: :search,
        args: [:query],
        default_options: [
          load: [:tour_guide]
        ]

      define :update_tour_guide_trip, action: :update

      define :destroy_tour_guide_trip, action: :destroy
    end

    resource Restaurant do
      define :create_restaurant, action: :create

      define :search_restaurants,
        action: :search,
        args: [:query],
        default_options: [
          load: []
        ]

      define :search_restaurants_by_location,
        action: :search,
        args: [:query],
        default_options: [
          load: []
        ]

      define :get_restaurant_by_id, action: :read, get_by: :id
      define :update_restaurant, action: :update

      define :destroy_restaurant, action: :destroy
    end
  end

  def count_all_resources do
    restaurant_count =
    Restaurant
    |> Ash.read!()
    |> Enum.count()

    transport_count =
    Transport
    |> Ash.read!()
    |> Enum.count()

    hotel_count =
    Hotel
    |> Ash.read!()
    |> Enum.count()


    tour_guide_count =
    TourGuide
    |> Ash.read!()
    |> Enum.count()


    %{
      restaurant_count: restaurant_count,
      transport_count: transport_count,
      hotel_count: hotel_count,
      tour_guide_count: tour_guide_count
    }
  end
end
