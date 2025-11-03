defmodule HappyTour.TourRoutes.RouteAttraction do
  use Ash.Resource,
    otp_app: :happy_tour,
    domain: HappyTour.TourRoutes,
    data_layer: AshPostgres.DataLayer

  use Namespace, TourRoutes

  postgres do
    table "tour_routes_route_attractions"
    repo(HappyTour.Repo)

    references do
      reference(:route, index?: true, on_delete: :delete)
      reference(:attraction, index?: true, on_delete: :delete)
    end
  end

  actions do
    defaults [:read, :destroy, create: :*, update: :*]
  end

  relationships do
    belongs_to :route, TourRoutes.Route, primary_key?: true, allow_nil?: false, public?: true

    belongs_to :attraction, TourRoutes.Attraction,
      primary_key?: true,
      allow_nil?: false,
      public?: true
  end
end
